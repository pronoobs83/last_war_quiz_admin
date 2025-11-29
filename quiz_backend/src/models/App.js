import { DataTypes } from 'sequelize';
import sequelize from '../config/database.js';

const App = sequelize.define('App', {
  app_id: {
    type: DataTypes.UUID,
    defaultValue: DataTypes.UUIDV4,
    primaryKey: true
  },
  app_name: {
    type: DataTypes.STRING(100),
    allowNull: false,
    unique: true
  },
  package_name: {
    type: DataTypes.STRING(100),
    allowNull: false,
    unique: true,
    comment: 'Android package name (e.g., com.quizmaster.math)'
  },
  domain: {
    type: DataTypes.STRING(100),
    allowNull: true,
    comment: 'Web domain (e.g., mathquiz.com)'
  },
  theme_config: {
    type: DataTypes.JSONB,
    defaultValue: {
      primary_color: '#2196F3',
      secondary_color: '#FF9800',
      logo_url: null
    }
  },
  ad_config: {
    type: DataTypes.JSONB,
    defaultValue: {
      applovin_key: null,
      unity_key: null,
      show_banner: true,
      show_interstitial: true,
      show_rewarded: true
    }
  },
  status: {
    type: DataTypes.ENUM('active', 'inactive', 'maintenance'),
    defaultValue: 'active'
  }
}, {
  tableName: 'apps',
  timestamps: true,
  underscored: true
});

export default App;
