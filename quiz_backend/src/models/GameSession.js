import { DataTypes } from 'sequelize';
import sequelize from '../config/database.js';

const GameSession = sequelize.define('GameSession', {
  session_id: {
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
  game_mode: {
    type: DataTypes.ENUM('daily_quiz', 'true_false', 'fun_learn', 'self_challenge', 'battle', 'contest'),
    allowNull: false
  },
  score: {
    type: DataTypes.INTEGER,
    defaultValue: 0
  },
  correct_answers: {
    type: DataTypes.INTEGER,
    defaultValue: 0
  },
  wrong_answers: {
    type: DataTypes.INTEGER,
    defaultValue: 0
  },
  coins_earned: {
    type: DataTypes.INTEGER,
    defaultValue: 0
  },
  experience_earned: {
    type: DataTypes.INTEGER,
    defaultValue: 0
  },
  time_taken: {
    type: DataTypes.INTEGER,
    defaultValue: 0,
    comment: 'Time taken in seconds'
  },
  completed: {
    type: DataTypes.BOOLEAN,
    defaultValue: false
  },
  opponent_id: {
    type: DataTypes.UUID,
    allowNull: true,
    references: {
      model: 'users',
      key: 'user_id'
    },
    comment: 'For battle mode'
  }
}, {
  tableName: 'game_sessions',
  timestamps: true,
  underscored: true,
  indexes: [
    {
      fields: ['user_id', 'created_at']
    },
    {
      fields: ['app_id']
    }
  ]
});

export default GameSession;
