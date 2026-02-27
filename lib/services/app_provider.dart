import 'package:flutter/foundation.dart';
import '../models/recipe_model.dart';
import 'auth_service.dart';

class AppProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  UserProfile? _userProfile;
  bool _isLoggedIn = false;
  bool _isLoading = false;
  bool _isInitializing = true;
  String? _error;

  UserProfile? get userProfile => _userProfile;
  bool get isLoggedIn => _isLoggedIn;
  bool get isLoading => _isLoading;
  bool get isInitializing => _isInitializing;
  String? get error => _error;

  AppProvider() {
    _init();
  }

  Future<void> _init() async {
    _isInitializing = true;
    notifyListeners();
    try {
      final loggedIn = await _authService.isLoggedIn();
      if (loggedIn) {
        _userProfile = await _authService.getMe();
        _isLoggedIn = true;
      }
    } catch (_) {
      _isLoggedIn = false;
    }
    _isInitializing = false;
    notifyListeners();
  }

  void _setLoading(bool v) {
    _isLoading = v;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  // ── Auth ──────────────────────────────────────────

  Future<bool> signIn(String email, String password) async {
    _setLoading(true);
    _error = null;
    try {
      final res = await _authService.login(email: email, password: password);
      _userProfile = UserProfile.fromJson(res['user'] as Map<String, dynamic>);
      _isLoggedIn = true;
      _setLoading(false);
      return true;
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
      return false;
    }
  }

  Future<bool> signUp(String name, String email, String password) async {
    _setLoading(true);
    _error = null;
    try {
      final res = await _authService.register(name: name, email: email, password: password);
      _userProfile = UserProfile.fromJson(res['user'] as Map<String, dynamic>);
      _isLoggedIn = true;
      _setLoading(false);
      return true;
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
      return false;
    }
  }

  Future<bool> sendPasswordReset(String email) async {
    _setLoading(true);
    _error = null;
    try {
      await _authService.forgotPassword(email);
      _setLoading(false);
      return true;
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
      return false;
    }
  }

  Future<void> signOut() async {
    await _authService.logout();
    _userProfile = null;
    _isLoggedIn = false;
    notifyListeners();
  }

  // ── Favorites ─────────────────────────────────────

  Future<void> toggleFavorite(String recipeId) async {
    try {
      final updatedIds = await _authService.toggleFavorite(recipeId);
      if (_userProfile != null) {
        _userProfile = UserProfile(
          id: _userProfile!.id,
          name: _userProfile!.name,
          email: _userProfile!.email,
          avatarUrl: _userProfile!.avatarUrl,
          favoriteRecipeIds: updatedIds,
        );
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  bool isFavorite(String recipeId) =>
      _userProfile?.favoriteRecipeIds.contains(recipeId) ?? false;
}