import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/recipe_model.dart';
import '../../services/app_provider.dart';
import '../../services/recipe_service.dart';
import '../../utils/app_theme.dart';
import '../../widgets/recipe_card.dart';
import '../../widgets/loading_widget.dart';
import '../recipes/recipe_list_screen.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});
  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  List<Recipe> _popular = [];
  bool _loading = true;

  static const List<Map<String, dynamic>> _cats = [
    {'label': 'Breakfast', 'icon': Icons.breakfast_dining_outlined, 'color': Color(0xFFFF9B42)},
    {'label': 'Lunch', 'icon': Icons.lunch_dining_outlined, 'color': Color(0xFF4CAF78)},
    {'label': 'Dinner', 'icon': Icons.dinner_dining_outlined, 'color': Color(0xFFC8593A)},
    {'label': 'Snacks', 'icon': Icons.fastfood_outlined, 'color': Color(0xFF6B7F5E)},
    {'label': 'Desserts', 'icon': Icons.cake_outlined, 'color': Color(0xFFE478C4)},
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final recipes = await RecipeService().getAllRecipes(limit: 10);
      if (mounted) setState(() { _popular = recipes; _loading = false; });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final firstName = provider.userProfile?.name.split(' ').first ?? 'Chef';

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: _load,
          child: CustomScrollView(slivers: [
            // Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Hello, $firstName 👋', style: Theme.of(context).textTheme.bodyMedium),
                    const SizedBox(height: 4),
                    Text('What will you cook today?', style: Theme.of(context).textTheme.displaySmall),
                  ]),
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: AppColors.primaryPale,
                    child: Text(
                      provider.userProfile?.initials ?? 'U',
                      style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 16),
                    ),
                  ),
                ]),
              ),
            ),

            // Featured banner
            SliverToBoxAdapter(
              child: Container(
                margin: const EdgeInsets.all(20),
                height: 170,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [AppColors.primary, AppColors.primaryLight], begin: Alignment.topLeft, end: Alignment.bottomRight),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Stack(children: [
                  Positioned(right: -30, top: -30,
                    child: Container(width: 130, height: 130, decoration: BoxDecoration(color: Colors.white.withOpacity(0.08), shape: BoxShape.circle))),
                  Positioned(right: 30, bottom: -40,
                    child: Container(width: 100, height: 100, decoration: BoxDecoration(color: Colors.white.withOpacity(0.06), shape: BoxShape.circle))),
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(20)),
                        child: const Text("Today's Pick", style: TextStyle(color: Colors.white, fontSize: 11)),
                      ),
                      const SizedBox(height: 10),
                      const Text('Creamy Tuscan\nGarlic Pasta',
                          style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700, height: 1.25)),
                      const SizedBox(height: 8),
                      Row(children: const [
                        Icon(Icons.timer_outlined, color: Colors.white70, size: 14),
                        SizedBox(width: 4),
                        Text('30 min', style: TextStyle(color: Colors.white70, fontSize: 12)),
                        SizedBox(width: 12),
                        Icon(Icons.star_rounded, color: Colors.white70, size: 14),
                        SizedBox(width: 4),
                        Text('4.8', style: TextStyle(color: Colors.white70, fontSize: 12)),
                      ]),
                    ]),
                  ),
                ]),
              ),
            ),

            // Categories title
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: Text('Explore Categories', style: Theme.of(context).textTheme.headlineSmall),
              ),
            ),

            // Category grid
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (ctx, i) => _CatCard(
                    label: _cats[i]['label'],
                    icon: _cats[i]['icon'],
                    color: _cats[i]['color'],
                    onTap: () => Navigator.push(ctx, MaterialPageRoute(builder: (_) => RecipeListScreen(category: _cats[i]['label']))),
                  ),
                  childCount: _cats.length,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 1.35),
              ),
            ),

            // Popular section
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text('Popular Recipes', style: Theme.of(context).textTheme.headlineSmall),
                  TextButton(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RecipeListScreen())),
                    child: const Text('See all', style: TextStyle(color: AppColors.primary)),
                  ),
                ]),
              ),
            ),

            SliverToBoxAdapter(
              child: SizedBox(
                height: 220,
                child: _loading
                    ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                    : _popular.isEmpty
                        ? Center(child: Text('No recipes yet', style: Theme.of(context).textTheme.bodyMedium))
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            scrollDirection: Axis.horizontal,
                            itemCount: _popular.length,
                            itemBuilder: (_, i) => HorizontalRecipeCard(recipe: _popular[i]),
                          ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ]),
        ),
      ),
    );
  }
}

class _CatCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _CatCard({required this.label, required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(
            width: 56, height: 56,
            decoration: BoxDecoration(color: color.withOpacity(0.15), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 10),
          Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: color)),
        ]),
      ),
    );
  }
}