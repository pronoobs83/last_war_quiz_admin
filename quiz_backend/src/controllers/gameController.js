import { GameSession, UserAppProfile, User, Leaderboard } from '../models/index.js';
import { Op } from 'sequelize';

/**
 * Start a new game session
 */
export const startGame = async (req, res) => {
  try {
    const { app_id, game_mode } = req.body;
    const userId = req.userId;

    if (!app_id || !game_mode) {
      return res.status(400).json({
        success: false,
        message: 'app_id and game_mode are required.'
      });
    }

    // Create game session
    const session = await GameSession.create({
      user_id: userId,
      app_id,
      game_mode
    });

    res.status(201).json({
      success: true,
      message: 'Game session started.',
      data: {
        session_id: session.session_id,
        game_mode: session.game_mode,
        created_at: session.created_at
      }
    });
  } catch (error) {
    console.error('Start game error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to start game.',
      error: error.message
    });
  }
};

/**
 * Submit game results
 */
export const submitGameResults = async (req, res) => {
  try {
    const { 
      session_id, 
      score, 
      correct_answers, 
      wrong_answers, 
      time_taken,
      app_id 
    } = req.body;
    const userId = req.userId;

    if (!session_id || !app_id) {
      return res.status(400).json({
        success: false,
        message: 'session_id and app_id are required.'
      });
    }

    // Get game session
    const session = await GameSession.findByPk(session_id);
    if (!session) {
      return res.status(404).json({
        success: false,
        message: 'Game session not found.'
      });
    }

    if (session.user_id !== userId) {
      return res.status(403).json({
        success: false,
        message: 'Unauthorized to submit results for this session.'
      });
    }

    if (session.completed) {
      return res.status(400).json({
        success: false,
        message: 'Game session already completed.'
      });
    }

    // Calculate rewards
    const coinsEarned = Math.floor(score / 10);
    const experienceEarned = correct_answers * 5;

    // Update game session
    await session.update({
      score,
      correct_answers,
      wrong_answers,
      time_taken,
      coins_earned: coinsEarned,
      experience_earned: experienceEarned,
      completed: true
    });

    // Update user app profile
    const profile = await UserAppProfile.findOne({
      where: { user_id: userId, app_id }
    });

    if (profile) {
      await profile.increment({
        coins: coinsEarned,
        experience: experienceEarned,
        total_games_played: 1,
        total_correct_answers: correct_answers,
        total_wrong_answers: wrong_answers
      });

      // Update highest score
      if (score > profile.highest_score) {
        await profile.update({ highest_score: score });
      }

      // Check for level up (every 100 XP = 1 level)
      const newLevel = Math.floor((profile.experience + experienceEarned) / 100) + 1;
      if (newLevel > profile.level) {
        await profile.update({ level: newLevel });
      }

      // Update statistics based on game mode
      const stats = profile.statistics || {};
      if (session.game_mode === 'daily_quiz') {
        stats.daily_quiz_played = (stats.daily_quiz_played || 0) + 1;
        stats.last_daily_quiz = new Date().toISOString();
      }
      await profile.update({ statistics: stats });
    }

    // Update or create leaderboard entry
    await updateLeaderboard(userId, app_id, score);

    res.status(200).json({
      success: true,
      message: 'Game results submitted successfully.',
      data: {
        coins_earned: coinsEarned,
        experience_earned: experienceEarned,
        new_total_coins: profile ? profile.coins + coinsEarned : coinsEarned,
        new_level: profile ? Math.floor((profile.experience + experienceEarned) / 100) + 1 : 1
      }
    });
  } catch (error) {
    console.error('Submit game results error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to submit game results.',
      error: error.message
    });
  }
};

/**
 * Get user game history
 */
export const getGameHistory = async (req, res) => {
  try {
    const { app_id, limit = 20, offset = 0 } = req.query;
    const userId = req.userId;

    const whereClause = { user_id: userId, completed: true };
    if (app_id) {
      whereClause.app_id = app_id;
    }

    const sessions = await GameSession.findAll({
      where: whereClause,
      order: [['created_at', 'DESC']],
      limit: parseInt(limit),
      offset: parseInt(offset),
      attributes: [
        'session_id',
        'game_mode',
        'score',
        'correct_answers',
        'wrong_answers',
        'coins_earned',
        'time_taken',
        'created_at'
      ]
    });

    const total = await GameSession.count({ where: whereClause });

    res.status(200).json({
      success: true,
      data: {
        sessions,
        total,
        limit: parseInt(limit),
        offset: parseInt(offset)
      }
    });
  } catch (error) {
    console.error('Get game history error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to fetch game history.',
      error: error.message
    });
  }
};

/**
 * Helper function to update leaderboard
 */
async function updateLeaderboard(userId, appId, score) {
  const today = new Date();
  const periodStart = new Date(today.getFullYear(), today.getMonth(), today.getDate());
  const periodEnd = periodStart;

  // Update daily leaderboard
  const [leaderboard, created] = await Leaderboard.findOrCreate({
    where: {
      user_id: userId,
      app_id: appId,
      leaderboard_type: 'daily',
      period_start: periodStart
    },
    defaults: {
      score: score,
      period_end: periodEnd
    }
  });

  if (!created) {
    // Update if new score is higher
    if (score > leaderboard.score) {
      await leaderboard.update({ score });
    }
  }

  // Similar logic for weekly, monthly, all_time can be added here
}

export default {
  startGame,
  submitGameResults,
  getGameHistory
};
