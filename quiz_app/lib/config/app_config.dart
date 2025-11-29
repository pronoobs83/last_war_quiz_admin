class AppConfig {
  // API Configuration
  static const String apiBaseUrl = 'http://localhost:3000/api';
  
  // App Configuration (change for each app instance)
  static const String appId = '00000000-0000-0000-0000-000000000001'; // Replace with actual UUID
  static const String appName = 'Quiz Master';
  static const String packageName = 'com.quizmaster.general';
  
  // Theme Colors
  static const int primaryColor = 0xFF2196F3;
  static const int secondaryColor = 0xFFFF9800;
  static const int accentColor = 0xFF4CAF50;
  
  // Game Configuration
  static const int maxLives = 5;
  static const int lifeRegenerationMinutes = 30;
  static const int pointsPerCorrectAnswer = 10;
  static const int coinsPerLevel = 50;
  
  // API Endpoints
  static String get authRegister => '$apiBaseUrl/auth/register';
  static String get authLogin => '$apiBaseUrl/auth/login';
  static String get authOAuth => '$apiBaseUrl/auth/oauth';
  static String get authProfile => '$apiBaseUrl/auth/profile';
  static String get quizCategories => '$apiBaseUrl/quiz/categories';
  static String get quizQuestions => '$apiBaseUrl/quiz/questions';
  static String get quizVerify => '$apiBaseUrl/quiz/verify';
  static String get gameStart => '$apiBaseUrl/game/start';
  static String get gameSubmit => '$apiBaseUrl/game/submit';
  static String get gameHistory => '$apiBaseUrl/game/history';
  static String get leaderboard => '$apiBaseUrl/leaderboard';
  static String get leaderboardRank => '$apiBaseUrl/leaderboard/rank';
  static String appProfile(String appId) => '$apiBaseUrl/profile/$appId';
  static String get profileCoins => '$apiBaseUrl/profile/coins';
  static String get profileLivesRegenerate => '$apiBaseUrl/profile/lives/regenerate';
  static String get profileLivesUse => '$apiBaseUrl/profile/lives/use';
}
