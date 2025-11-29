class AppProfile {
  final String profileId;
  final int coins;
  final int level;
  final int experience;
  final int lives;
  final DateTime livesUpdatedAt;
  final int totalGamesPlayed;
  final int totalCorrectAnswers;
  final int totalWrongAnswers;
  final int highestScore;
  final Map<String, dynamic> statistics;
  final bool isNew;

  AppProfile({
    required this.profileId,
    required this.coins,
    required this.level,
    required this.experience,
    required this.lives,
    required this.livesUpdatedAt,
    this.totalGamesPlayed = 0,
    this.totalCorrectAnswers = 0,
    this.totalWrongAnswers = 0,
    this.highestScore = 0,
    this.statistics = const {},
    this.isNew = false,
  });

  factory AppProfile.fromJson(Map<String, dynamic> json) {
    return AppProfile(
      profileId: json['profile_id'] ?? '',
      coins: json['coins'] ?? 0,
      level: json['level'] ?? 1,
      experience: json['experience'] ?? 0,
      lives: json['lives'] ?? 5,
      livesUpdatedAt: json['lives_updated_at'] != null
          ? DateTime.parse(json['lives_updated_at'])
          : DateTime.now(),
      totalGamesPlayed: json['total_games_played'] ?? 0,
      totalCorrectAnswers: json['total_correct_answers'] ?? 0,
      totalWrongAnswers: json['total_wrong_answers'] ?? 0,
      highestScore: json['highest_score'] ?? 0,
      statistics: json['statistics'] ?? {},
      isNew: json['is_new'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'profile_id': profileId,
      'coins': coins,
      'level': level,
      'experience': experience,
      'lives': lives,
      'lives_updated_at': livesUpdatedAt.toIso8601String(),
      'total_games_played': totalGamesPlayed,
      'total_correct_answers': totalCorrectAnswers,
      'total_wrong_answers': totalWrongAnswers,
      'highest_score': highestScore,
      'statistics': statistics,
      'is_new': isNew,
    };
  }

  // Calculate accuracy percentage
  double get accuracy {
    if (totalGamesPlayed == 0) return 0.0;
    return (totalCorrectAnswers / (totalCorrectAnswers + totalWrongAnswers)) * 100;
  }

  // Calculate experience needed for next level
  int get experienceForNextLevel {
    return (level * 100) - experience;
  }

  // Calculate level progress percentage
  double get levelProgress {
    int currentLevelXp = experience - ((level - 1) * 100);
    return (currentLevelXp / 100) * 100;
  }
}
