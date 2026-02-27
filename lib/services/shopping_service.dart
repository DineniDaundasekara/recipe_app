import '../models/recipe_model.dart';
import '../utils/api_constants.dart';
import 'api_service.dart';

class ShoppingService {
  Future<List<ShoppingItem>> getList() async {
    final res = await ApiService.get(ApiConstants.shopping);
    return (res['items'] as List<dynamic>)
        .map((e) => ShoppingItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<ShoppingItem> addItem({
    required String name,
    required String quantity,
    required String unit,
  }) async {
    final res = await ApiService.post(ApiConstants.shopping, {
      'name': name,
      'quantity': quantity,
      'unit': unit,
    });
    return ShoppingItem.fromJson(res['item'] as Map<String, dynamic>);
  }

  Future<void> addFromRecipe(String recipeId) async {
    await ApiService.post(ApiConstants.fromRecipe(recipeId), {});
  }

  Future<void> toggleItem(String id, bool isChecked) async {
    await ApiService.put(
        ApiConstants.shoppingItem(id), {'isChecked': isChecked});
  }

  Future<void> deleteItem(String id) async {
    await ApiService.delete(ApiConstants.shoppingItem(id));
  }

  Future<void> clearChecked() async {
    await ApiService.delete(ApiConstants.clearChecked);
  }

  Future<void> clearAll() async {
    await ApiService.delete(ApiConstants.clearAll);
  }
}