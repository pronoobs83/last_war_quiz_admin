import '../models/game_session.dart';
import '../config/app_config.dart';
import 'api_service.dart';

class GameService {
  final ApiService _apiService = ApiService();

  // Start a new game session
  Future<GameSession> startGame({
    required String gameMode,
  }) async {
    try {
      final response = await _apiService.post(
        AppConfig.gameStart,
        body: {
          'app_id': AppConfig.appId,
          'game_mode': gameMode,
        },
        requiresAuth: true,
      );

      if (response['success'] == true) {
        return GameSession.fromJson(response['data']);
      }

      throw Exception('Failed to start game');
    } catch (e) {
      rethrow;
    }
  }

  // Submit game results
  Future<Map<String, dynamic>> submitGameResults({
    required String sessionId,
    required int score,
    required int correctAnswers,
    required int wrongAnswers,
    required int timeTaken,
  }) async {
    try {
      final response = await _apiService.post(
        AppConfig.gameSubmit,
        body: {
          'session_id': sessionId,
          'app_id': AppConfig.appId,
          'score': score,
          'correct_answers': correctAnswers,
          'wrong_answers': wrongAnswers,
          'time_taken': timeTaken,
        },
        requiresAuth: true,
      );

      if (response['success'] == true) {
        return response['data'];
      }

      throw Exception('Failed to submit game results');
    } catch (e) {
      rethrow;
    }
  }

  // Get game history
  Future<List<GameSession>> getGameHistory({
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final response = await _apiService.get(
        AppConfig.gameHistory,
        queryParams: {
          'app_id': AppConfig.appId,
          'limit': limit.toString(),
          'offset': offset.toString(),
        },
        requiresAuth: true,
      );

      if (response['success'] == true) {
        final List sessionsData = response['data']['sessions'];
        return sessionsData.map((s) => GameSession.fromJson(s)).toList();
      }

      throw Exception('Failed to load game history');
    } catch (e) {
      rethrow;
    }
  }
}
