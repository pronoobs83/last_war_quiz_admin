class GameSession {
  final String sessionId;
  final String gameMode;
  final int score;
  final int correctAnswers;
  final int wrongAnswers;
  final int coinsEarned;
  final int experienceEarned;
  final int timeTaken;
  final bool completed;
  final DateTime createdAt;

  GameSession({
    required this.sessionId,
    required this.gameMode,
    this.score = 0,
    this.correctAnswers = 0,
    this.wrongAnswers = 0,
    this.coinsEarned = 0,
    this.experienceEarned = 0,
    this.timeTaken = 0,
    this.completed = false,
    required this.createdAt,
  });

  factory GameSession.fromJson(Map<String, dynamic> json) {
    return GameSession(
      sessionId: json['session_id'] ?? '',
      gameMode: json['game_mode'] ?? '',
      score: json['score'] ?? 0,
      correctAnswers: json['correct_answers'] ?? 0,
      wrongAnswers: json['wrong_answers'] ?? 0,
      coinsEarned: json['coins_earned'] ?? 0,
      experienceEarned: json['experience_earned'] ?? 0,
      timeTaken: json['time_taken'] ?? 0,
      completed: json['completed'] ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'session_id': sessionId,
      'game_mode': gameMode,
      'score': score,
      'correct_answers': correctAnswers,
      'wrong_answers': wrongAnswers,
      'coins_earned': coinsEarned,
      'experience_earned': experienceEarned,
      'time_taken': timeTaken,
      'completed': completed,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
