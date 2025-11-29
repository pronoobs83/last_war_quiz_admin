import { Leaderboard, User, UserAppProfile } from '../models/index.js';
import { Op } from 'sequelize';
import sequelize from '../config/database.js';

/**
 * Get leaderboard
 */
export const getLeaderboard = async (req, res) => {
  try {
    const { app_id, type = 'daily', limit = 50 } = req.query;

    if (!app_id) {
      return res.status(400).json({
        success: false,
        message: 'app_id is required.'
      });
    }

    // Calculate period based on type
    const today = new Date();
    let periodStart;

    switch (type) {
      case 'daily':
        periodStart = new Date(today.getFullYear(), today.getMonth(), today.getDate());
        break;
      case 'weekly':
        const dayOfWeek = today.getDay();
        periodStart = new Date(today);
        periodStart.setDate(today.getDate() - dayOfWeek);
        periodStart.setHours(0, 0, 0, 0);
        break;
      case 'monthly':
        periodStart = new Date(today.getFullYear(), today.getMonth(), 1);
        break;
      case 'all_time':
        periodStart = new Date(2020, 0, 1); // Or any date in the past
        break;
      default:
        periodStart = new Date(today.getFullYear(), today.getMonth(), today.getDate());
    }

    // Get leaderboard entries
    const leaderboardEntries = await Leaderboard.findAll({
      where: {
        app_id,
        leaderboard_type: type,
        period_start: {
          [Op.gte]: periodStart
        }
      },
      include: [{
        model: User,
        attributes: ['user_id', 'username', 'profile_picture']
      }],
      order: [['score', 'DESC']],
      limit: parseInt(limit)
    });

    // Add rank to each entry
    const rankedEntries = leaderboardEntries.map((entry, index) => ({
      rank: index + 1,
      user_id: entry.User.user_id,
      username: entry.User.username,
      profile_picture: entry.User.profile_picture,
      score: entry.score
    }));

    res.status(200).json({
      success: true,
      data: {
        leaderboard: rankedEntries,
        type,
        count: rankedEntries.length
      }
    });
  } catch (error) {
    console.error('Get leaderboard error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to fetch leaderboard.',
      error: error.message
    });
  }
};

/**
 * Get user rank
 */
export const getUserRank = async (req, res) => {
  try {
    const { app_id, type = 'daily' } = req.query;
    const userId = req.userId;

    if (!app_id) {
      return res.status(400).json({
        success: false,
        message: 'app_id is required.'
      });
    }

    // Calculate period
    const today = new Date();
    let periodStart;

    switch (type) {
      case 'daily':
        periodStart = new Date(today.getFullYear(), today.getMonth(), today.getDate());
        break;
      case 'weekly':
        const dayOfWeek = today.getDay();
        periodStart = new Date(today);
        periodStart.setDate(today.getDate() - dayOfWeek);
        periodStart.setHours(0, 0, 0, 0);
        break;
      case 'monthly':
        periodStart = new Date(today.getFullYear(), today.getMonth(), 1);
        break;
      case 'all_time':
        periodStart = new Date(2020, 0, 1);
        break;
      default:
        periodStart = new Date(today.getFullYear(), today.getMonth(), today.getDate());
    }

    // Get user's entry
    const userEntry = await Leaderboard.findOne({
      where: {
        user_id: userId,
        app_id,
        leaderboard_type: type,
        period_start: {
          [Op.gte]: periodStart
        }
      }
    });

    if (!userEntry) {
      return res.status(200).json({
        success: true,
        data: {
          rank: null,
          score: 0,
          message: 'User has no entry in this leaderboard yet.'
        }
      });
    }

    // Calculate rank
    const rank = await Leaderboard.count({
      where: {
        app_id,
        leaderboard_type: type,
        period_start: {
          [Op.gte]: periodStart
        },
        score: {
          [Op.gt]: userEntry.score
        }
      }
    }) + 1;

    res.status(200).json({
      success: true,
      data: {
        rank,
        score: userEntry.score,
        type
      }
    });
  } catch (error) {
    console.error('Get user rank error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to fetch user rank.',
      error: error.message
    });
  }
};

export default {
  getLeaderboard,
  getUserRank
};
