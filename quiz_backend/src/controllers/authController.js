import { User, UserAppProfile, App } from '../models/index.js';
import { generateToken } from '../utils/jwt.js';

/**
 * Register with email and password
 */
export const register = async (req, res) => {
  try {
    const { email, password, username, app_id } = req.body;

    // Validation
    if (!email || !password) {
      return res.status(400).json({
        success: false,
        message: 'Email and password are required.'
      });
    }

    // Check if user exists
    const existingUser = await User.findOne({ where: { email } });
    if (existingUser) {
      return res.status(400).json({
        success: false,
        message: 'User with this email already exists.'
      });
    }

    // Create user
    const user = await User.create({
      email,
      username: username || email.split('@')[0],
      password_hash: password, // Will be hashed by model hook
      auth_provider: 'email'
    });

    // Create app profile if app_id provided
    let appProfile = null;
    if (app_id) {
      appProfile = await UserAppProfile.create({
        user_id: user.user_id,
        app_id,
        coins: 100, // Welcome bonus
        is_new: true
      });
    }

    // Generate JWT token
    const token = generateToken({
      user_id: user.user_id,
      email: user.email
    });

    res.status(201).json({
      success: true,
      message: 'User registered successfully.',
      data: {
        user: {
          user_id: user.user_id,
          email: user.email,
          username: user.username,
          auth_provider: user.auth_provider
        },
        token,
        app_profile: appProfile ? {
          coins: appProfile.coins,
          level: appProfile.level,
          is_new: appProfile.is_new
        } : null
      }
    });
  } catch (error) {
    console.error('Register error:', error);
    res.status(500).json({
      success: false,
      message: 'Registration failed.',
      error: error.message
    });
  }
};

/**
 * Login with email and password
 */
export const login = async (req, res) => {
  try {
    const { email, password, app_id } = req.body;

    // Validation
    if (!email || !password) {
      return res.status(400).json({
        success: false,
        message: 'Email and password are required.'
      });
    }

    // Find user
    const user = await User.findOne({ where: { email } });
    if (!user) {
      return res.status(401).json({
        success: false,
        message: 'Invalid email or password.'
      });
    }

    // Validate password
    const isValidPassword = await user.validatePassword(password);
    if (!isValidPassword) {
      return res.status(401).json({
        success: false,
        message: 'Invalid email or password.'
      });
    }

    // Update last login
    await user.update({ last_login: new Date() });

    // Get or create app profile
    let appProfile = null;
    if (app_id) {
      appProfile = await UserAppProfile.findOne({
        where: { user_id: user.user_id, app_id }
      });

      if (!appProfile) {
        // Create new app profile for this app
        appProfile = await UserAppProfile.create({
          user_id: user.user_id,
          app_id,
          coins: 100, // Welcome bonus
          is_new: true
        });
      }
    }

    // Generate JWT token
    const token = generateToken({
      user_id: user.user_id,
      email: user.email
    });

    res.status(200).json({
      success: true,
      message: 'Login successful.',
      data: {
        user: {
          user_id: user.user_id,
          email: user.email,
          username: user.username,
          profile_picture: user.profile_picture,
          is_premium: user.is_premium,
          auth_provider: user.auth_provider
        },
        token,
        app_profile: appProfile ? {
          profile_id: appProfile.profile_id,
          coins: appProfile.coins,
          level: appProfile.level,
          lives: appProfile.lives,
          experience: appProfile.experience,
          is_new: appProfile.is_new,
          statistics: appProfile.statistics
        } : null
      }
    });
  } catch (error) {
    console.error('Login error:', error);
    res.status(500).json({
      success: false,
      message: 'Login failed.',
      error: error.message
    });
  }
};

/**
 * OAuth login (Google, Facebook)
 */
export const oauthLogin = async (req, res) => {
  try {
    const { provider, oauth_provider_id, email, username, profile_picture, app_id } = req.body;

    // Validation
    if (!provider || !oauth_provider_id || !email) {
      return res.status(400).json({
        success: false,
        message: 'Provider, OAuth ID, and email are required.'
      });
    }

    // Find or create user
    let user = await User.findOne({
      where: { 
        auth_provider: provider,
        oauth_provider_id 
      }
    });

    if (!user) {
      // Check if email exists with different provider
      const existingUser = await User.findOne({ where: { email } });
      if (existingUser) {
        return res.status(400).json({
          success: false,
          message: `User with this email already exists with ${existingUser.auth_provider} provider.`
        });
      }

      // Create new user
      user = await User.create({
        email,
        username: username || email.split('@')[0],
        auth_provider: provider,
        oauth_provider_id,
        profile_picture,
        is_verified: true // OAuth users are auto-verified
      });
    } else {
      // Update user info
      await user.update({
        last_login: new Date(),
        profile_picture: profile_picture || user.profile_picture
      });
    }

    // Get or create app profile
    let appProfile = null;
    if (app_id) {
      appProfile = await UserAppProfile.findOne({
        where: { user_id: user.user_id, app_id }
      });

      if (!appProfile) {
        appProfile = await UserAppProfile.create({
          user_id: user.user_id,
          app_id,
          coins: 100,
          is_new: true
        });
      }
    }

    // Generate JWT token
    const token = generateToken({
      user_id: user.user_id,
      email: user.email
    });

    res.status(200).json({
      success: true,
      message: 'OAuth login successful.',
      data: {
        user: {
          user_id: user.user_id,
          email: user.email,
          username: user.username,
          profile_picture: user.profile_picture,
          is_premium: user.is_premium,
          auth_provider: user.auth_provider
        },
        token,
        app_profile: appProfile ? {
          profile_id: appProfile.profile_id,
          coins: appProfile.coins,
          level: appProfile.level,
          lives: appProfile.lives,
          experience: appProfile.experience,
          is_new: appProfile.is_new,
          statistics: appProfile.statistics
        } : null
      }
    });
  } catch (error) {
    console.error('OAuth login error:', error);
    res.status(500).json({
      success: false,
      message: 'OAuth login failed.',
      error: error.message
    });
  }
};

/**
 * Get current user profile
 */
export const getProfile = async (req, res) => {
  try {
    const user = req.user;

    // Get all app profiles
    const appProfiles = await UserAppProfile.findAll({
      where: { user_id: user.user_id },
      include: [{
        model: App,
        attributes: ['app_id', 'app_name', 'package_name', 'domain']
      }]
    });

    res.status(200).json({
      success: true,
      data: {
        user: {
          user_id: user.user_id,
          email: user.email,
          username: user.username,
          profile_picture: user.profile_picture,
          is_premium: user.is_premium,
          premium_expires_at: user.premium_expires_at,
          auth_provider: user.auth_provider,
          created_at: user.created_at
        },
        app_profiles: appProfiles
      }
    });
  } catch (error) {
    console.error('Get profile error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to fetch profile.',
      error: error.message
    });
  }
};

export default {
  register,
  login,
  oauthLogin,
  getProfile
};
