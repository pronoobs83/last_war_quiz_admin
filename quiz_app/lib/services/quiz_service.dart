import '../models/question.dart';
import '../config/app_config.dart';
import 'api_service.dart';

class QuizService {
  final ApiService _apiService = ApiService();

  // Get categories
  Future<List<Category>> getCategories() async {
    try {
      final response = await _apiService.get(
        AppConfig.quizCategories,
        queryParams: {'app_id': AppConfig.appId},
      );

      if (response['success'] == true) {
        final List categoriesData = response['data']['categories'];
        return categoriesData.map((c) => Category.fromJson(c)).toList();
      }

      throw Exception('Failed to load categories');
    } catch (e) {
      rethrow;
    }
  }

  // Get questions
  Future<List<Question>> getQuestions({
    String? categoryId,
    String? difficulty,
    int limit = 10,
    String? questionType,
  }) async {
    try {
      final queryParams = {
        'app_id': AppConfig.appId,
        'limit': limit.toString(),
      };

      if (categoryId != null) queryParams['category_id'] = categoryId;
      if (difficulty != null) queryParams['difficulty'] = difficulty;
      if (questionType != null) queryParams['question_type'] = questionType;

      final response = await _apiService.get(
        AppConfig.quizQuestions,
        queryParams: queryParams,
        requiresAuth: true,
      );

      if (response['success'] == true) {
        final List questionsData = response['data']['questions'];
        return questionsData.map((q) => Question.fromJson(q)).toList();
      }

      throw Exception('Failed to load questions');
    } catch (e) {
      rethrow;
    }
  }

  // Verify answer
  Future<Map<String, dynamic>> verifyAnswer({
    required String questionId,
    required String userAnswer,
  }) async {
    try {
      final response = await _apiService.post(
        AppConfig.quizVerify,
        body: {
          'question_id': questionId,
          'user_answer': userAnswer,
        },
        requiresAuth: true,
      );

      if (response['success'] == true) {
        return response['data'];
      }

      throw Exception('Failed to verify answer');
    } catch (e) {
      rethrow;
    }
  }
}
