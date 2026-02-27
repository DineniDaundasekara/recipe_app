// Models — all data comes from our Node.js/MongoDB backend via REST API

class Ingredient {
  final String name;
  final String quantity;
  final String unit;

  const Ingredient({required this.name, required this.quantity, required this.unit});

  factory Ingredient.fromJson(Map<String, dynamic> j) => Ingredient(
        name: j['name'] ?? '',
        quantity: j['quantity'] ?? '',
        unit: j['unit'] ?? '',
      );

  Map<String, dynamic> toJson() => {'name': name, 'quantity': quantity, 'unit': unit};
}

class NutritionFacts {
  final int calories;
  final double protein, carbs, fat, fiber;

  const NutritionFacts({
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.fiber,
  });

  factory NutritionFacts.fromJson(Map<String, dynamic> j) => NutritionFacts(
        calories: (j['calories'] ?? 0).toInt(),
        protein: (j['protein'] ?? 0).toDouble(),
        carbs: (j['carbs'] ?? 0).toDouble(),
        fat: (j['fat'] ?? 0).toDouble(),
        fiber: (j['fiber'] ?? 0).toDouble(),
      );

  factory NutritionFacts.empty() =>
      const NutritionFacts(calories: 0, protein: 0, carbs: 0, fat: 0, fiber: 0);

  Map<String, dynamic> toJson() =>
      {'calories': calories, 'protein': protein, 'carbs': carbs, 'fat': fat, 'fiber': fiber};
}

class Recipe {
  final String id;
  final String name;
  final String description;
  final String category;
  final String cuisineType;
  final String imageUrl;
  final int prepTime;
  final int cookTime;
  final int servings;
  final String difficulty;
  final List<String> dietaryTags;
  final List<Ingredient> ingredients;
  final List<String> steps;
  final NutritionFacts nutrition;
  final double rating;
  final int reviewCount;
  final String authorId;
  final String authorName;
  final DateTime createdAt;

  const Recipe({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.cuisineType,
    required this.imageUrl,
    required this.prepTime,
    required this.cookTime,
    required this.servings,
    required this.difficulty,
    required this.dietaryTags,
    required this.ingredients,
    required this.steps,
    required this.nutrition,
    required this.rating,
    required this.reviewCount,
    required this.authorId,
    required this.authorName,
    required this.createdAt,
  });

  int get totalTime => prepTime + cookTime;

  factory Recipe.fromJson(Map<String, dynamic> j) => Recipe(
        id: j['_id'] ?? j['id'] ?? '',
        name: j['name'] ?? '',
        description: j['description'] ?? '',
        category: j['category'] ?? '',
        cuisineType: j['cuisineType'] ?? '',
        imageUrl: j['imageUrl'] ?? '',
        prepTime: (j['prepTime'] ?? 0).toInt(),
        cookTime: (j['cookTime'] ?? 0).toInt(),
        servings: (j['servings'] ?? 1).toInt(),
        difficulty: j['difficulty'] ?? 'Easy',
        dietaryTags: List<String>.from(j['dietaryTags'] ?? []),
        ingredients: (j['ingredients'] as List<dynamic>? ?? [])
            .map((e) => Ingredient.fromJson(e as Map<String, dynamic>))
            .toList(),
        steps: List<String>.from(j['steps'] ?? []),
        nutrition: j['nutrition'] != null
            ? NutritionFacts.fromJson(j['nutrition'] as Map<String, dynamic>)
            : NutritionFacts.empty(),
        rating: (j['rating'] ?? 0).toDouble(),
        reviewCount: (j['reviewCount'] ?? 0).toInt(),
        authorId: j['authorId'] ?? '',
        authorName: j['authorName'] ?? '',
        createdAt: j['createdAt'] != null
            ? DateTime.tryParse(j['createdAt'].toString()) ?? DateTime.now()
            : DateTime.now(),
      );
}

class Comment {
  final String id;
  final String userId;
  final String userName;
  final String userAvatar;
  final String text;
  final double rating;
  final DateTime createdAt;

  const Comment({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userAvatar,
    required this.text,
    required this.rating,
    required this.createdAt,
  });

  factory Comment.fromJson(Map<String, dynamic> j) => Comment(
        id: j['_id'] ?? '',
        userId: j['userId'] ?? '',
        userName: j['userName'] ?? 'Anonymous',
        userAvatar: j['userAvatar'] ?? '',
        text: j['text'] ?? '',
        rating: (j['rating'] ?? 0).toDouble(),
        createdAt: j['createdAt'] != null
            ? DateTime.tryParse(j['createdAt'].toString()) ?? DateTime.now()
            : DateTime.now(),
      );
}

class ShoppingItem {
  final String id;
  String name;
  String quantity;
  String unit;
  bool isChecked;
  String? recipeId;
  String? recipeName;

  ShoppingItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.unit,
    this.isChecked = false,
    this.recipeId,
    this.recipeName,
  });

  factory ShoppingItem.fromJson(Map<String, dynamic> j) => ShoppingItem(
        id: j['_id'] ?? '',
        name: j['name'] ?? '',
        quantity: j['quantity'] ?? '',
        unit: j['unit'] ?? '',
        isChecked: j['isChecked'] ?? false,
        recipeId: j['recipeId'],
        recipeName: j['recipeName'],
      );
}

class UserProfile {
  final String id;
  final String name;
  final String email;
  final String avatarUrl;
  final List<String> favoriteRecipeIds;

  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.avatarUrl,
    required this.favoriteRecipeIds,
  });

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
        id: j['id'] ?? j['_id'] ?? '',
        name: j['name'] ?? '',
        email: j['email'] ?? '',
        avatarUrl: j['avatarUrl'] ?? '',
        favoriteRecipeIds: List<String>.from(
          (j['favoriteRecipeIds'] ?? []).map((e) => e.toString()),
        ),
      );

  String get initials {
    if (name.isEmpty) return 'U';
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return parts[0][0].toUpperCase();
  }
}