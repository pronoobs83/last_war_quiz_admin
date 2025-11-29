import { DataTypes } from 'sequelize';
import sequelize from '../config/database.js';

const Question = sequelize.define('Question', {
  question_id: {
    type: DataTypes.UUID,
    defaultValue: DataTypes.UUIDV4,
    primaryKey: true
  },
  app_id: {
    type: DataTypes.UUID,
    allowNull: true,
    references: {
      model: 'apps',
      key: 'app_id'
    },
    comment: 'Null for shared questions across all apps'
  },
  category_id: {
    type: DataTypes.UUID,
    allowNull: false,
    references: {
      model: 'categories',
      key: 'category_id'
    }
  },
  question_type: {
    type: DataTypes.ENUM('multiple_choice', 'true_false', 'guess_word', 'audio', 'image'),
    defaultValue: 'multiple_choice'
  },
  question_text: {
    type: DataTypes.TEXT,
    allowNull: false
  },
  options: {
    type: DataTypes.JSONB,
    allowNull: false,
    comment: 'Array of options for multiple choice',
    validate: {
      isValidOptions(value) {
        if (!Array.isArray(value) || value.length < 2) {
          throw new Error('Options must be an array with at least 2 items');
        }
      }
    }
  },
  correct_answer: {
    type: DataTypes.STRING(500),
    allowNull: false,
    comment: 'Index or value of correct answer'
  },
  explanation: {
    type: DataTypes.TEXT,
    allowNull: true,
    comment: 'Explanation for the correct answer'
  },
  difficulty: {
    type: DataTypes.ENUM('easy', 'medium', 'hard'),
    defaultValue: 'medium'
  },
  points: {
    type: DataTypes.INTEGER,
    defaultValue: 10,
    comment: 'Points awarded for correct answer'
  },
  time_limit: {
    type: DataTypes.INTEGER,
    defaultValue: 30,
    comment: 'Time limit in seconds'
  },
  media_url: {
    type: DataTypes.STRING(500),
    allowNull: true,
    comment: 'URL for audio/image questions'
  },
  is_active: {
    type: DataTypes.BOOLEAN,
    defaultValue: true
  },
  times_answered: {
    type: DataTypes.INTEGER,
    defaultValue: 0
  },
  times_correct: {
    type: DataTypes.INTEGER,
    defaultValue: 0
  }
}, {
  tableName: 'questions',
  timestamps: true,
  underscored: true,
  indexes: [
    {
      fields: ['category_id']
    },
    {
      fields: ['difficulty']
    },
    {
      fields: ['app_id']
    }
  ]
});

export default Question;
