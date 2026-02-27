import '../models/recipe_model.dart';
import '../utils/api_constants.dart';
import 'api_service.dart';

class RecipeService {
  // ── All recipes ───────────────────────────────────
  Future<List<Recipe>> getAllRecipes({int limit = 50}) async {
    final res = await ApiService.get('${ApiConstants.recipes}?limit=$limit');
    return (res['recipes'] as List<dynamic>)
        .map((e) => Recipe.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // ── By category ───────────────────────────────────
  Future<List<Recipe>> getByCategory(String category) async {
    final res =
        await ApiService.get('${ApiConstants.recipes}?category=${Uri.encodeComponent(category)}');
    return (res['recipes'] as List<dynamic>)
        .map((e) => Recipe.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // ── Single recipe ─────────────────────────────────
  Future<Recipe?> getById(String id) async {
    try {
      final res = await ApiService.get(ApiConstants.recipeById(id));
      return Recipe.fromJson(res['recipe'] as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  // ── Search ────────────────────────────────────────
  Future<List<Recipe>> search(String query) async {
    final res = await ApiService.get(
        '${ApiConstants.recipes}?search=${Uri.encodeComponent(query)}');
    return (res['recipes'] as List<dynamic>)
        .map((e) => Recipe.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // ── Filter ────────────────────────────────────────
  Future<List<Recipe>> filter({
    String? cuisineType,
    String? difficulty,
    List<String>? dietaryTags,
  }) async {
    final params = <String>[];
    if (cuisineType != null && cuisineType.isNotEmpty && cuisineType != 'All') {
      params.add('cuisineType=${Uri.encodeComponent(cuisineType)}');
    }
    if (difficulty != null && difficulty.isNotEmpty && difficulty != 'All') {
      params.add('difficulty=${Uri.encodeComponent(difficulty)}');
    }
    if (dietaryTags != null && dietaryTags.isNotEmpty) {
      params.add('dietaryTags=${Uri.encodeComponent(dietaryTags.join(','))}');
    }
    final query = params.isEmpty ? '' : '?${params.join('&')}';
    final res = await ApiService.get('${ApiConstants.recipes}$query');
    return (res['recipes'] as List<dynamic>)
        .map((e) => Recipe.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // ── Multiple recipes by IDs (favorites) ──────────
  Future<List<Recipe>> getByIds(List<String> ids) async {
    if (ids.isEmpty) return [];
    final futures = ids.map((id) => getById(id));
    final results = await Future.wait(futures);
    return results.whereType<Recipe>().toList();
  }

  // ── Comments ──────────────────────────────────────
  Future<List<Comment>> getComments(String recipeId) async {
    final res = await ApiService.get(ApiConstants.recipeComments(recipeId));
    return (res['comments'] as List<dynamic>)
        .map((e) => Comment.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> addComment({
    required String recipeId,
    required String text,
    required double rating,
  }) async {
    await ApiService.post(ApiConstants.recipeComments(recipeId), {
      'text': text,
      'rating': rating,
    });
  }
}