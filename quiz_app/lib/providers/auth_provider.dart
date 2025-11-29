import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../models/app_profile.dart';
import '../services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();

  User? _user;
  AppProfile? _appProfile;
  bool _isLoading = false;
  String? _error;

  User? get user => _user;
  AppProfile? get appProfile => _appProfile;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _authService.isAuthenticated;

  // Initialize
  Future<void> init() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _authService.init();
      _user = _authService.currentUser;
      _appProfile = _authService.currentAppProfile;
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Register
  Future<bool> register({
    required String email,
    required String password,
    String? username,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _authService.register(
        email: email,
        password: password,
        username: username,
      );
      
      _user = _authService.currentUser;
      _appProfile = _authService.currentAppProfile;
      _isLoading = false;
      notifyListeners();
      
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Login
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _authService.login(
        email: email,
        password: password,
      );
      
      _user = _authService.currentUser;
      _appProfile = _authService.currentAppProfile;
      _isLoading = false;
      notifyListeners();
      
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // OAuth login
  Future<bool> oauthLogin({
    required String provider,
    required String oauthProviderId,
    required String email,
    String? username,
    String? profilePicture,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _authService.oauthLogin(
        provider: provider,
        oauthProviderId: oauthProviderId,
        email: email,
        username: username,
        profilePicture: profilePicture,
      );
      
      _user = _authService.currentUser;
      _appProfile = _authService.currentAppProfile;
      _isLoading = false;
      notifyListeners();
      
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Refresh profile
  Future<void> refreshProfile() async {
    try {
      await _authService.refreshAppProfile();
      _appProfile = _authService.currentAppProfile;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // Logout
  Future<void> logout() async {
    await _authService.logout();
    _user = null;
    _appProfile = null;
    _error = null;
    notifyListeners();
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
