import 'package:flutter/material.dart';
import '../../models/recipe_model.dart';
import '../../services/recipe_service.dart';
import '../../utils/app_theme.dart';
import '../../widgets/recipe_card.dart';
import '../../widgets/loading_widget.dart';

class RecipeListScreen extends StatefulWidget {
  final String? category;
  const RecipeListScreen({super.key, this.category});
  @override
  State<RecipeListScreen> createState() => _RecipeListScreenState();
}

class _RecipeListScreenState extends State<RecipeListScreen> {
  List<Recipe> _recipes = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final results = widget.category != null
          ? await RecipeService().getByCategory(widget.category!)
          : await RecipeService().getAllRecipes();
      if (mounted) setState(() { _recipes = results; _loading = false; });
    } catch (e) {
      if (mounted) setState(() { _error = e.toString(); _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category ?? 'All Recipes'),
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new, size: 20), onPressed: () => Navigator.pop(context)),
      ),
      body: _loading
          ? const LoadingOverlay()
          : _error != null
              ? EmptyState(icon: Icons.error_outline, title: 'Something went wrong', subtitle: _error)
              : _recipes.isEmpty
                  ? EmptyState(icon: Icons.no_meals_outlined, title: 'No recipes yet',
                      subtitle: widget.category != null ? 'No ${widget.category} recipes found' : 'Check back soon')
                  : RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: _load,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(20),
                        itemCount: _recipes.length,
                        itemBuilder: (_, i) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: RecipeListCard(recipe: _recipes[i]),
                        ),
                      ),
                    ),
    );
  }
}