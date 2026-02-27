class ApiConstants {
  // ─────────────────────────────────────────────────────────
  // 🔧 CHANGE THIS to your backend URL:
  //
  //  • Local development (Android emulator): http://10.0.2.2:5000
  //  • Local development (iOS simulator):    http://localhost:5000
  //  • Local development (Physical device):  http://YOUR_PC_IP:5000
  //  • Production (e.g. Render/Railway):     https://your-app.onrender.com
  // ─────────────────────────────────────────────────────────
  static const String baseUrl = 'http://10.0.2.2:5000';
  // For physical device (use your PC's local IP):
//static const String baseUrl = 'http://192.168.1.100:5000';

  static const String apiBase = '$baseUrl/api';

  // Auth
  static const String register = '$apiBase/auth/register';
  static const String login = '$apiBase/auth/login';
  static const String me = '$apiBase/auth/me';
  static const String updateMe = '$apiBase/auth/me';
  static const String avatar = '$apiBase/auth/avatar';
  static const String forgotPassword = '$apiBase/auth/forgot-password';
  static const String toggleFavorite = '$apiBase/auth/toggle-favorite';

  // Recipes
  static const String recipes = '$apiBase/recipes';
  static String recipeById(String id) => '$apiBase/recipes/$id';
  static String recipeComments(String id) => '$apiBase/recipes/$id/comments';

  // Shopping
  static const String shopping = '$apiBase/shopping';
  static String shoppingItem(String id) => '$apiBase/shopping/$id';
  static const String addFromRecipe = '$apiBase/shopping/from-recipe';
  static String fromRecipe(String recipeId) => '$apiBase/shopping/from-recipe/$recipeId';
  static const String clearChecked = '$apiBase/shopping/clear/checked';
  static const String clearAll = '$apiBase/shopping/clear/all';
}