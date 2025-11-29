import { DataTypes } from 'sequelize';
import sequelize from '../config/database.js';

const Leaderboard = sequelize.define('Leaderboard', {
  leaderboard_id: {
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
  leaderboard_type: {
    type: DataTypes.ENUM('daily', 'weekly', 'monthly', 'all_time'),
    allowNull: false
  },
  score: {
    type: DataTypes.INTEGER,
    defaultValue: 0
  },
  rank: {
    type: DataTypes.INTEGER,
    allowNull: true
  },
  period_start: {
    type: DataTypes.DATEONLY,
    allowNull: false
  },
  period_end: {
    type: DataTypes.DATEONLY,
    allowNull: false
  }
}, {
  tableName: 'leaderboards',
  timestamps: true,
  underscored: true,
  indexes: [
    {
      unique: true,
      fields: ['user_id', 'app_id', 'leaderboard_type', 'period_start']
    },
    {
      fields: ['app_id', 'leaderboard_type', 'score']
    }
  ]
});

export default Leaderboard;
