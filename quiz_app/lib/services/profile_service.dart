import '../config/app_config.dart';
import 'api_service.dart';

class ProfileService {
  final ApiService _apiService = ApiService();

  // Update coins
  Future<Map<String, dynamic>> updateCoins({
    required int amount,
    String? reason,
  }) async {
    try {
      final response = await _apiService.post(
        AppConfig.profileCoins,
        body: {
          'app_id': AppConfig.appId,
          'amount': amount,
          'reason': reason,
        },
        requiresAuth: true,
      );

      if (response['success'] == true) {
        return response['data'];
      }

      throw Exception('Failed to update coins');
    } catch (e) {
      rethrow;
    }
  }

  // Regenerate lives
  Future<Map<String, dynamic>> regenerateLives() async {
    try {
      final response = await _apiService.post(
        AppConfig.profileLivesRegenerate,
        body: {
          'app_id': AppConfig.appId,
        },
        requiresAuth: true,
      );

      if (response['success'] == true) {
        return response['data'];
      }

      throw Exception('Failed to regenerate lives');
    } catch (e) {
      rethrow;
    }
  }

  // Use a life
  Future<Map<String, dynamic>> useLife() async {
    try {
      final response = await _apiService.post(
        AppConfig.profileLivesUse,
        body: {
          'app_id': AppConfig.appId,
        },
        requiresAuth: true,
      );

      if (response['success'] == true) {
        return response['data'];
      }

      throw Exception('Failed to use life');
    } catch (e) {
      rethrow;
    }
  }

  // Get leaderboard
  Future<List<Map<String, dynamic>>> getLeaderboard({
    String type = 'daily',
    int limit = 50,
  }) async {
    try {
      final response = await _apiService.get(
        AppConfig.leaderboard,
        queryParams: {
          'app_id': AppConfig.appId,
          'type': type,
          'limit': limit.toString(),
        },
      );

      if (response['success'] == true) {
        final List leaderboardData = response['data']['leaderboard'];
        return leaderboardData.cast<Map<String, dynamic>>();
      }

      throw Exception('Failed to load leaderboard');
    } catch (e) {
      rethrow;
    }
  }

  // Get user rank
  Future<Map<String, dynamic>> getUserRank({
    String type = 'daily',
  }) async {
    try {
      final response = await _apiService.get(
        AppConfig.leaderboardRank,
        queryParams: {
          'app_id': AppConfig.appId,
          'type': type,
        },
        requiresAuth: true,
      );

      if (response['success'] == true) {
        return response['data'];
      }

      throw Exception('Failed to get user rank');
    } catch (e) {
      rethrow;
    }
  }
}
