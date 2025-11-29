class Question {
  final String questionId;
  final String questionType;
  final String questionText;
  final List<String> options;
  final String difficulty;
  final int points;
  final int timeLimit;
  final String? mediaUrl;
  final Category? category;

  Question({
    required this.questionId,
    required this.questionType,
    required this.questionText,
    required this.options,
    required this.difficulty,
    required this.points,
    required this.timeLimit,
    this.mediaUrl,
    this.category,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      questionId: json['question_id'] ?? '',
      questionType: json['question_type'] ?? 'multiple_choice',
      questionText: json['question_text'] ?? '',
      options: List<String>.from(json['options'] ?? []),
      difficulty: json['difficulty'] ?? 'medium',
      points: json['points'] ?? 10,
      timeLimit: json['time_limit'] ?? 30,
      mediaUrl: json['media_url'],
      category: json['category'] != null
          ? Category.fromJson(json['category'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'question_id': questionId,
      'question_type': questionType,
      'question_text': questionText,
      'options': options,
      'difficulty': difficulty,
      'points': points,
      'time_limit': timeLimit,
      'media_url': mediaUrl,
      'category': category?.toJson(),
    };
  }
}

class Category {
  final String categoryId;
  final String name;
  final String? description;
  final String? iconUrl;

  Category({
    required this.categoryId,
    required this.name,
    this.description,
    this.iconUrl,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      categoryId: json['category_id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'],
      iconUrl: json['icon_url'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'category_id': categoryId,
      'name': name,
      'description': description,
      'icon_url': iconUrl,
    };
  }
}
