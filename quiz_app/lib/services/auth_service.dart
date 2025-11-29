import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../models/app_profile.dart';
import '../config/app_config.dart';
import 'api_service.dart';

class AuthService {
  final ApiService _apiService = ApiService();

  User? _currentUser;
  AppProfile? _currentAppProfile;

  User? get currentUser => _currentUser;
  AppProfile? get currentAppProfile => _currentAppProfile;
  bool get isAuthenticated => _apiService.isAuthenticated;

  // Initialize auth service
  Future<void> init() async {
    await _apiService.init();
    if (_apiService.isAuthenticated) {
      try {
        await loadProfile();
      } catch (e) {
        // Token might be invalid, clear it
        await logout();
      }
    }
  }

  // Register with email and password
  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    String? username,
  }) async {
    try {
      final response = await _apiService.post(
        AppConfig.authRegister,
        body: {
          'email': email,
          'password': password,
          'username': username,
          'app_id': AppConfig.appId,
        },
      );

      if (response['success'] == true) {
        final data = response['data'];
        
        // Save token
        await _apiService.setToken(data['token']);
        
        // Save user and profile
        _currentUser = User.fromJson(data['user']);
        if (data['app_profile'] != null) {
          _currentAppProfile = AppProfile.fromJson(data['app_profile']);
        }

        return response;
      }

      throw Exception(response['message'] ?? 'Registration failed');
    } catch (e) {
      rethrow;
    }
  }

  // Login with email and password
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _apiService.post(
        AppConfig.authLogin,
        body: {
          'email': email,
          'password': password,
          'app_id': AppConfig.appId,
        },
      );

      if (response['success'] == true) {
        final data = response['data'];
        
        // Save token
        await _apiService.setToken(data['token']);
        
        // Save user and profile
        _currentUser = User.fromJson(data['user']);
        if (data['app_profile'] != null) {
          _currentAppProfile = AppProfile.fromJson(data['app_profile']);
        }

        return response;
      }

      throw Exception(response['message'] ?? 'Login failed');
    } catch (e) {
      rethrow;
    }
  }

  // OAuth login (Google, Facebook)
  Future<Map<String, dynamic>> oauthLogin({
    required String provider,
    required String oauthProviderId,
    required String email,
    String? username,
    String? profilePicture,
  }) async {
    try {
      final response = await _apiService.post(
        AppConfig.authOAuth,
        body: {
          'provider': provider,
          'oauth_provider_id': oauthProviderId,
          'email': email,
          'username': username,
          'profile_picture': profilePicture,
          'app_id': AppConfig.appId,
        },
      );

      if (response['success'] == true) {
        final data = response['data'];
        
        // Save token
        await _apiService.setToken(data['token']);
        
        // Save user and profile
        _currentUser = User.fromJson(data['user']);
        if (data['app_profile'] != null) {
          _currentAppProfile = AppProfile.fromJson(data['app_profile']);
        }

        return response;
      }

      throw Exception(response['message'] ?? 'OAuth login failed');
    } catch (e) {
      rethrow;
    }
  }

  // Load user profile
  Future<void> loadProfile() async {
    try {
      final response = await _apiService.get(
        AppConfig.authProfile,
        requiresAuth: true,
      );

      if (response['success'] == true) {
        final data = response['data'];
        _currentUser = User.fromJson(data['user']);
        
        // Find app profile for current app
        if (data['app_profiles'] != null) {
          final List profiles = data['app_profiles'];
          final appProfile = profiles.firstWhere(
            (p) => p['app_id'] == AppConfig.appId,
            orElse: () => null,
          );
          
          if (appProfile != null) {
            _currentAppProfile = AppProfile.fromJson(appProfile);
          }
        }
      }
    } catch (e) {
      rethrow;
    }
  }

  // Refresh app profile
  Future<void> refreshAppProfile() async {
    try {
      final response = await _apiService.get(
        AppConfig.appProfile(AppConfig.appId),
        requiresAuth: true,
      );

      if (response['success'] == true) {
        final data = response['data'];
        if (data['profile'] != null) {
          _currentAppProfile = AppProfile.fromJson(data['profile']);
        }
      }
    } catch (e) {
      rethrow;
    }
  }

  // Logout
  Future<void> logout() async {
    _currentUser = null;
    _currentAppProfile = null;
    await _apiService.clearToken();
    
    // Clear all stored data
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  // Check if user is logged in
  bool isLoggedIn() {
    return _apiService.isAuthenticated && _currentUser != null;
  }
}
