import '../models/recipe_model.dart';
import '../utils/api_constants.dart';
import 'api_service.dart';

class AuthService {
  // ── Register ──────────────────────────────────────
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final res = await ApiService.post(ApiConstants.register, {
      'name': name.trim(),
      'email': email.trim(),
      'password': password,
    });
    await ApiService.saveToken(res['token']);
    return res;
  }

  // ── Login ─────────────────────────────────────────
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final res = await ApiService.post(ApiConstants.login, {
      'email': email.trim(),
      'password': password,
    });
    await ApiService.saveToken(res['token']);
    return res;
  }

  // ── Logout ────────────────────────────────────────
  Future<void> logout() async {
    await ApiService.clearToken();
  }

  // ── Get current user ──────────────────────────────
  Future<UserProfile?> getMe() async {
    try {
      final res = await ApiService.get(ApiConstants.me);
      return UserProfile.fromJson(res['user'] as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  // ── Check if logged in ────────────────────────────
  Future<bool> isLoggedIn() async {
    final token = await ApiService.getToken();
    if (token == null) return false;
    try {
      await ApiService.get(ApiConstants.me);
      return true;
    } catch (_) {
      await ApiService.clearToken();
      return false;
    }
  }

  // ── Forgot password ───────────────────────────────
  Future<void> forgotPassword(String email) async {
    await ApiService.post(ApiConstants.forgotPassword, {'email': email.trim()});
  }

  // ── Toggle favorite ───────────────────────────────
  Future<List<String>> toggleFavorite(String recipeId) async {
    final res = await ApiService.post(ApiConstants.toggleFavorite, {'recipeId': recipeId});
    return List<String>.from(
        (res['favoriteRecipeIds'] ?? []).map((e) => e.toString()));
  }
}