import sequelize from '../config/database.js';
import App from './App.js';
import User from './User.js';
import UserAppProfile from './UserAppProfile.js';
import Category from './Category.js';
import Question from './Question.js';
import GameSession from './GameSession.js';
import Leaderboard from './Leaderboard.js';

// Define relationships

// App relationships
App.hasMany(UserAppProfile, { foreignKey: 'app_id', onDelete: 'CASCADE' });
App.hasMany(Category, { foreignKey: 'app_id', onDelete: 'CASCADE' });
App.hasMany(Question, { foreignKey: 'app_id', onDelete: 'CASCADE' });
App.hasMany(GameSession, { foreignKey: 'app_id', onDelete: 'CASCADE' });
App.hasMany(Leaderboard, { foreignKey: 'app_id', onDelete: 'CASCADE' });

// User relationships
User.hasMany(UserAppProfile, { foreignKey: 'user_id', onDelete: 'CASCADE' });
User.hasMany(GameSession, { foreignKey: 'user_id', onDelete: 'CASCADE' });
User.hasMany(Leaderboard, { foreignKey: 'user_id', onDelete: 'CASCADE' });

// UserAppProfile relationships
UserAppProfile.belongsTo(User, { foreignKey: 'user_id' });
UserAppProfile.belongsTo(App, { foreignKey: 'app_id' });

// Category relationships
Category.belongsTo(App, { foreignKey: 'app_id' });
Category.hasMany(Question, { foreignKey: 'category_id', onDelete: 'CASCADE' });

// Question relationships
Question.belongsTo(App, { foreignKey: 'app_id' });
Question.belongsTo(Category, { foreignKey: 'category_id' });

// GameSession relationships
GameSession.belongsTo(User, { foreignKey: 'user_id' });
GameSession.belongsTo(App, { foreignKey: 'app_id' });
GameSession.belongsTo(User, { as: 'Opponent', foreignKey: 'opponent_id' });

// Leaderboard relationships
Leaderboard.belongsTo(User, { foreignKey: 'user_id' });
Leaderboard.belongsTo(App, { foreignKey: 'app_id' });

export {
  sequelize,
  App,
  User,
  UserAppProfile,
  Category,
  Question,
  GameSession,
  Leaderboard
};

export default {
  sequelize,
  App,
  User,
  UserAppProfile,
  Category,
  Question,
  GameSession,
  Leaderboard
};
