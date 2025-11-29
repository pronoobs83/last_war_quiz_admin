import { DataTypes } from 'sequelize';
import sequelize from '../config/database.js';

const UserAppProfile = sequelize.define('UserAppProfile', {
  profile_id: {
    type: DataTypes.UUID,
    defaultValue: DataTypes.UUIDV4,
    primaryKey: true
  },
  user_id: {
    type: DataTypes.UUID,
    allowNull: false,
    references: {
      model: 'users',
      key: 'user_id'
    }
  },
  app_id: {
    type: DataTypes.UUID,
    allowNull: false,
    references: {
      model: 'apps',
      key: 'app_id'
    }
  },
  coins: {
    type: DataTypes.INTEGER,
    defaultValue: 100,
    comment: 'App-specific coins'
  },
  level: {
    type: DataTypes.INTEGER,
    defaultValue: 1
  },
  experience: {
    type: DataTypes.INTEGER,
    defaultValue: 0
  },
  lives: {
    type: DataTypes.INTEGER,
    defaultValue: 5,
    validate: {
      min: 0,
      max: 5
    }
  },
  lives_updated_at: {
    type: DataTypes.DATE,
    defaultValue: DataTypes.NOW
  },
  total_games_played: {
    type: DataTypes.INTEGER,
    defaultValue: 0
  },
  total_correct_answers: {
    type: DataTypes.INTEGER,
    defaultValue: 0
  },
  total_wrong_answers: {
    type: DataTypes.INTEGER,
    defaultValue: 0
  },
  highest_score: {
    type: DataTypes.INTEGER,
    defaultValue: 0
  },
  statistics: {
    type: DataTypes.JSONB,
    defaultValue: {
      daily_quiz_played: 0,
      battles_won: 0,
      battles_lost: 0,
      streak_days: 0,
      last_daily_quiz: null
    }
  },
  is_new: {
    type: DataTypes.BOOLEAN,
    defaultValue: true
  }
}, {
  tableName: 'user_app_profiles',
  timestamps: true,
  underscored: true,
  indexes: [
    {
      unique: true,
      fields: ['user_id', 'app_id']
    }
  ]
});

export default UserAppProfile;
