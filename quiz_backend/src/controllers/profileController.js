import { UserAppProfile, User, App } from '../models/index.js';

/**
 * Get user profile for specific app
 */
export const getAppProfile = async (req, res) => {
  try {
    const { app_id } = req.params;
    const userId = req.userId;

    const profile = await UserAppProfile.findOne({
      where: { user_id: userId, app_id },
      include: [{
        model: App,
        attributes: ['app_id', 'app_name', 'package_name', 'domain', 'theme_config']
      }]
    });

    if (!profile) {
      return res.status(404).json({
        success: false,
        message: 'Profile not found for this app.'
      });
    }

    res.status(200).json({
      success: true,
      data: {
        profile: {
          profile_id: profile.profile_id,
          coins: profile.coins,
          level: profile.level,
          experience: profile.experience,
          lives: profile.lives,
          lives_updated_at: profile.lives_updated_at,
          total_games_played: profile.total_games_played,
          total_correct_answers: profile.total_correct_answers,
          total_wrong_answers: profile.total_wrong_answers,
          highest_score: profile.highest_score,
          statistics: profile.statistics,
          app: profile.App
        }
      }
    });
  } catch (error) {
    console.error('Get app profile error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to fetch app profile.',
      error: error.message
    });
  }
};

/**
 * Update user coins
 */
export const updateCoins = async (req, res) => {
  try {
    const { app_id, amount, reason } = req.body;
    const userId = req.userId;

    if (!app_id || !amount) {
      return res.status(400).json({
        success: false,
        message: 'app_id and amount are required.'
      });
    }

    const profile = await UserAppProfile.findOne({
      where: { user_id: userId, app_id }
    });

    if (!profile) {
      return res.status(404).json({
        success: false,
        message: 'Profile not found for this app.'
      });
    }

    // Check if user has enough coins for deduction
    if (amount < 0 && profile.coins + amount < 0) {
      return res.status(400).json({
        success: false,
        message: 'Insufficient coins.'
      });
    }

    await profile.increment('coins', { by: amount });

    res.status(200).json({
      success: true,
      message: `${amount > 0 ? 'Added' : 'Deducted'} ${Math.abs(amount)} coins.`,
      data: {
        new_balance: profile.coins + amount,
        reason
      }
    });
  } catch (error) {
    console.error('Update coins error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to update coins.',
      error: error.message
    });
  }
};

/**
 * Regenerate lives
 */
export const regenerateLives = async (req, res) => {
  try {
    const { app_id } = req.body;
    const userId = req.userId;

    if (!app_id) {
      return res.status(400).json({
        success: false,
        message: 'app_id is required.'
      });
    }

    const profile = await UserAppProfile.findOne({
      where: { user_id: userId, app_id }
    });

    if (!profile) {
      return res.status(404).json({
        success: false,
        message: 'Profile not found for this app.'
      });
    }

    // Calculate time since last update
    const now = new Date();
    const lastUpdate = new Date(profile.lives_updated_at);
    const minutesElapsed = Math.floor((now - lastUpdate) / 1000 / 60);
    
    // Regenerate 1 life every 30 minutes
    const livesToAdd = Math.floor(minutesElapsed / 30);
    
    if (livesToAdd > 0 && profile.lives < 5) {
      const newLives = Math.min(5, profile.lives + livesToAdd);
      await profile.update({
        lives: newLives,
        lives_updated_at: now
      });

      return res.status(200).json({
        success: true,
        message: `Regenerated ${newLives - profile.lives} lives.`,
        data: {
          lives: newLives,
          next_life_in: 30 - (minutesElapsed % 30)
        }
      });
    }

    res.status(200).json({
      success: true,
      message: 'Lives already at maximum or not enough time elapsed.',
      data: {
        lives: profile.lives,
        next_life_in: profile.lives < 5 ? 30 - (minutesElapsed % 30) : null
      }
    });
  } catch (error) {
    console.error('Regenerate lives error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to regenerate lives.',
      error: error.message
    });
  }
};

/**
 * Use a life
 */
export const useLife = async (req, res) => {
  try {
    const { app_id } = req.body;
    const userId = req.userId;

    if (!app_id) {
      return res.status(400).json({
        success: false,
        message: 'app_id is required.'
      });
    }

    const profile = await UserAppProfile.findOne({
      where: { user_id: userId, app_id }
    });

    if (!profile) {
      return res.status(404).json({
        success: false,
        message: 'Profile not found for this app.'
      });
    }

    if (profile.lives <= 0) {
      return res.status(400).json({
        success: false,
        message: 'No lives available.'
      });
    }

    await profile.decrement('lives');

    res.status(200).json({
      success: true,
      message: 'Life used.',
      data: {
        remaining_lives: profile.lives - 1
      }
    });
  } catch (error) {
    console.error('Use life error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to use life.',
      error: error.message
    });
  }
};

export default {
  getAppProfile,
  updateCoins,
  regenerateLives,
  useLife
};
