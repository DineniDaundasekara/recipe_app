import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../../models/recipe_model.dart';
import '../../services/app_provider.dart';
import '../../services/recipe_service.dart';
import '../../services/shopping_service.dart';
import '../../utils/app_theme.dart';
import '../../utils/helpers.dart';

class RecipeDetailScreen extends StatefulWidget {
  final Recipe recipe;
  const RecipeDetailScreen({super.key, required this.recipe});
  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  final _commentCtrl = TextEditingController();
  final _recipeService = RecipeService();
  final _shoppingService = ShoppingService();

  double _userRating = 4.0;
  bool _addingToCart = false;
  bool _savingFav = false;
  bool _submittingComment = false;
  int _servings = 1;
  List<Comment> _comments = [];
  bool _loadingComments = true;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
    _servings = widget.recipe.servings;
    _loadComments();
  }

  @override
  void dispose() {
    _tabs.dispose();
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadComments() async {
    try {
      final comments = await _recipeService.getComments(widget.recipe.id);
      if (mounted) setState(() { _comments = comments; _loadingComments = false; });
    } catch (_) {
      if (mounted) setState(() => _loadingComments = false);
    }
  }

  Future<void> _toggleFavorite() async {
    setState(() => _savingFav = true);
    await context.read<AppProvider>().toggleFavorite(widget.recipe.id);
    setState(() => _savingFav = false);
  }

  Future<void> _addToShopping() async {
    setState(() => _addingToCart = true);
    try {
      await _shoppingService.addFromRecipe(widget.recipe.id);
      _showSnack('${widget.recipe.ingredients.length} ingredients added!');
    } catch (e) {
      _showSnack('Error: $e', isError: true);
    }
    setState(() => _addingToCart = false);
  }

  Future<void> _submitComment() async {
    final text = _commentCtrl.text.trim();
    if (text.isEmpty) return;
    setState(() => _submittingComment = true);
    try {
      await _recipeService.addComment(recipeId: widget.recipe.id, text: text, rating: _userRating);
      _commentCtrl.clear();
      await _loadComments();
      _showSnack('Review submitted!');
    } catch (e) {
      _showSnack('Error: $e', isError: true);
    }
    setState(() { _submittingComment = false; _userRating = 4.0; });
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: isError ? AppColors.error : AppColors.success,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final recipe = widget.recipe;
    final isFav = context.watch<AppProvider>().isFavorite(recipe.id);

    return Scaffold(
      body: CustomScrollView(slivers: [
        // Hero image AppBar
        SliverAppBar(
          expandedHeight: 320,
          pinned: true,
          stretch: true,
          leading: GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.9), shape: BoxShape.circle),
              child: const Icon(Icons.arrow_back_ios_new, size: 18, color: AppColors.charcoal),
            ),
          ),
          actions: [
            GestureDetector(
              onTap: _savingFav ? null : _toggleFavorite,
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.9), shape: BoxShape.circle),
                padding: const EdgeInsets.all(8),
                child: _savingFav
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary))
                    : Icon(isFav ? Icons.favorite : Icons.favorite_border,
                        color: isFav ? AppColors.primary : AppColors.mid, size: 22),
              ),
            ),
          ],
          flexibleSpace: FlexibleSpaceBar(
            background: recipe.imageUrl.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: recipe.imageUrl,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(color: AppColors.primaryPale),
                    errorWidget: (_, __, ___) => _imgPlaceholder(),
                  )
                : _imgPlaceholder(),
          ),
        ),

        // Recipe info
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Wrap(spacing: 8, children: [
                _Tag(recipe.category, color: AppColors.primary),
                if (recipe.cuisineType.isNotEmpty) _Tag(recipe.cuisineType, color: AppColors.secondary),
              ]),
              const SizedBox(height: 12),
              Text(recipe.name, style: Theme.of(context).textTheme.displayMedium),
              const SizedBox(height: 8),
              Text(recipe.description, style: Theme.of(context).textTheme.bodyLarge),
              const SizedBox(height: 14),
              Row(children: [
                const Icon(Icons.star_rounded, color: Color(0xFFFFB800), size: 20),
                const SizedBox(width: 4),
                Text(recipe.rating.toStringAsFixed(1),
                    style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.charcoal, fontSize: 15)),
                const SizedBox(width: 4),
                Text('(${recipe.reviewCount} reviews)', style: Theme.of(context).textTheme.bodySmall),
              ]),
              const SizedBox(height: 20),

              // Stats row
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
                decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.divider)),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                  _Stat(Icons.timer_outlined, Helpers.formatDuration(recipe.prepTime), 'Prep'),
                  _vDiv(),
                  _Stat(Icons.local_fire_department_outlined, Helpers.formatDuration(recipe.cookTime), 'Cook'),
                  _vDiv(),
                  _Stat(Icons.people_outline, '${recipe.servings}', 'Servings'),
                  _vDiv(),
                  _Stat(Icons.bar_chart, recipe.difficulty, 'Level'),
                ]),
              ),
              const SizedBox(height: 16),

              if (recipe.dietaryTags.isNotEmpty)
                Wrap(spacing: 8, runSpacing: 6, children: recipe.dietaryTags.map((t) =>
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(color: AppColors.secondary.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                    child: Text(t, style: const TextStyle(color: AppColors.secondary, fontSize: 12, fontWeight: FontWeight.w500)),
                  )
                ).toList()),
            ]),
          ),
        ),

        // Pinned TabBar
        SliverPersistentHeader(
          pinned: true,
          delegate: _TabDelegate(TabBar(
            controller: _tabs,
            indicatorColor: AppColors.primary,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.light,
            indicatorSize: TabBarIndicatorSize.label,
            tabs: const [Tab(text: 'Ingredients'), Tab(text: 'Steps'), Tab(text: 'Nutrition')],
          )),
        ),

        // Tab content
        SliverToBoxAdapter(
          child: SizedBox(
            height: 420,
            child: TabBarView(
              controller: _tabs,
              children: [
                _IngredientsTab(recipe: recipe, servings: _servings, onChanged: (v) => setState(() => _servings = v)),
                _StepsTab(steps: recipe.steps),
                _NutritionTab(nutrition: recipe.nutrition),
              ],
            ),
          ),
        ),

        // Comments
        SliverToBoxAdapter(child: _CommentsSection(
          comments: _comments,
          loading: _loadingComments,
          commentCtrl: _commentCtrl,
          userRating: _userRating,
          submitting: _submittingComment,
          onRatingChanged: (v) => setState(() => _userRating = v),
          onSubmit: _submitComment,
        )),

        const SliverToBoxAdapter(child: SizedBox(height: 110)),
      ]),

      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        decoration: const BoxDecoration(color: AppColors.surface, border: Border(top: BorderSide(color: AppColors.divider))),
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _addingToCart ? null : _addToShopping,
            icon: _addingToCart
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Icon(Icons.shopping_cart_outlined, size: 20),
            label: const Text('Add to Shopping List'),
          ),
        ),
      ),
    );
  }

  Widget _imgPlaceholder() => Container(
    color: AppColors.primaryPale,
    child: const Icon(Icons.restaurant, color: AppColors.primary, size: 80),
  );
  Widget _vDiv() => Container(width: 1, height: 40, color: AppColors.divider);
}

// ── Ingredients Tab ───────────────────────────────────
class _IngredientsTab extends StatelessWidget {
  final Recipe recipe;
  final int servings;
  final ValueChanged<int> onChanged;
  const _IngredientsTab({required this.recipe, required this.servings, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final mult = servings / recipe.servings;
    return ListView(padding: const EdgeInsets.all(20), children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text('${recipe.ingredients.length} Ingredients', style: Theme.of(context).textTheme.headlineSmall),
        Container(
          decoration: BoxDecoration(border: Border.all(color: AppColors.divider), borderRadius: BorderRadius.circular(12)),
          child: Row(children: [
            _SBtn(Icons.remove, servings > 1 ? () => onChanged(servings - 1) : null),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Text('$servings', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16))),
            _SBtn(Icons.add, () => onChanged(servings + 1)),
          ]),
        ),
      ]),
      const SizedBox(height: 16),
      ...recipe.ingredients.map((ing) => Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.divider))),
        child: Row(children: [
          Container(width: 8, height: 8, margin: const EdgeInsets.only(right: 16),
              decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle)),
          Expanded(child: Text(ing.name, style: Theme.of(context).textTheme.bodyLarge)),
          Text('${Helpers.adjustQuantity(ing.quantity, mult)} ${ing.unit}'.trim(),
              style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
        ]),
      )),
    ]);
  }
}

class _SBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  const _SBtn(this.icon, this.onTap);
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Padding(padding: const EdgeInsets.all(8),
        child: Icon(icon, size: 18, color: onTap != null ? AppColors.primary : AppColors.light)),
  );
}

// ── Steps Tab ─────────────────────────────────────────
class _StepsTab extends StatefulWidget {
  final List<String> steps;
  const _StepsTab({required this.steps});
  @override
  State<_StepsTab> createState() => _StepsTabState();
}

class _StepsTabState extends State<_StepsTab> {
  final Set<int> _done = {};
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: widget.steps.length,
      itemBuilder: (_, i) {
        final done = _done.contains(i);
        return GestureDetector(
          onTap: () => setState(() => done ? _done.remove(i) : _done.add(i)),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: done ? AppColors.success.withOpacity(0.05) : AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: done ? AppColors.success.withOpacity(0.4) : AppColors.divider),
            ),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 32, height: 32,
                decoration: BoxDecoration(color: done ? AppColors.success : AppColors.primary, shape: BoxShape.circle),
                child: Center(child: done
                    ? const Icon(Icons.check, color: Colors.white, size: 16)
                    : Text('${i + 1}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13))),
              ),
              const SizedBox(width: 14),
              Expanded(child: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(widget.steps[i], style: TextStyle(
                  color: done ? AppColors.light : AppColors.mid,
                  decoration: done ? TextDecoration.lineThrough : null,
                  height: 1.5, fontSize: 14,
                )),
              )),
            ]),
          ),
        );
      },
    );
  }
}

// ── Nutrition Tab ─────────────────────────────────────
class _NutritionTab extends StatelessWidget {
  final NutritionFacts nutrition;
  const _NutritionTab({required this.nutrition});
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(padding: const EdgeInsets.all(20), child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Nutrition Facts', style: Theme.of(context).textTheme.headlineSmall),
        Text('Per serving', style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 20),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 24),
          decoration: BoxDecoration(color: AppColors.primaryPale, borderRadius: BorderRadius.circular(16)),
          child: Column(children: [
            Text('${nutrition.calories}', style: const TextStyle(fontSize: 52, fontWeight: FontWeight.w700, color: AppColors.primary)),
            const Text('Calories', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w500)),
          ]),
        ),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(child: _NCard('Protein', '${nutrition.protein}g', const Color(0xFF4A90D9))),
          const SizedBox(width: 10),
          Expanded(child: _NCard('Carbs', '${nutrition.carbs}g', const Color(0xFFE8973A))),
          const SizedBox(width: 10),
          Expanded(child: _NCard('Fat', '${nutrition.fat}g', const Color(0xFFE84A4A))),
          const SizedBox(width: 10),
          Expanded(child: _NCard('Fiber', '${nutrition.fiber}g', AppColors.secondary)),
        ]),
        const SizedBox(height: 16),
        _MBar('Protein', nutrition.protein, 50, const Color(0xFF4A90D9)),
        _MBar('Carbs', nutrition.carbs, 300, const Color(0xFFE8973A)),
        _MBar('Fat', nutrition.fat, 65, const Color(0xFFE84A4A)),
        _MBar('Fiber', nutrition.fiber, 25, AppColors.secondary),
      ],
    ));
  }
}

class _NCard extends StatelessWidget {
  final String label, value;
  final Color color;
  const _NCard(this.label, this.value, this.color);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
    child: Column(children: [
      Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: color)),
      const SizedBox(height: 2),
      Text(label, style: const TextStyle(fontSize: 10, color: AppColors.mid)),
    ]),
  );
}

class _MBar extends StatelessWidget {
  final String label;
  final double value, max;
  final Color color;
  const _MBar(this.label, this.value, this.max, this.color);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.mid)),
        Text('${value}g', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color)),
      ]),
      const SizedBox(height: 6),
      ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: LinearProgressIndicator(
          value: (value / max).clamp(0.0, 1.0),
          minHeight: 6,
          backgroundColor: AppColors.divider,
          valueColor: AlwaysStoppedAnimation(color),
        ),
      ),
    ]),
  );
}

// ── Comments Section ──────────────────────────────────
class _CommentsSection extends StatelessWidget {
  final List<Comment> comments;
  final bool loading;
  final TextEditingController commentCtrl;
  final double userRating;
  final bool submitting;
  final ValueChanged<double> onRatingChanged;
  final VoidCallback onSubmit;
  const _CommentsSection({required this.comments, required this.loading, required this.commentCtrl, required this.userRating, required this.submitting, required this.onRatingChanged, required this.onSubmit});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Divider(),
        const SizedBox(height: 20),
        Text('Reviews & Comments', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 16),

        // Write review card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.divider)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Write a review', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            RatingBar.builder(
              initialRating: userRating,
              minRating: 1,
              allowHalfRating: true,
              itemSize: 30,
              itemBuilder: (_, __) => const Icon(Icons.star_rounded, color: Color(0xFFFFB800)),
              onRatingUpdate: onRatingChanged,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: commentCtrl,
              maxLines: 3,
              maxLength: 300,
              decoration: const InputDecoration(hintText: 'Share your experience...'),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: submitting ? null : onSubmit,
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 13)),
                child: submitting
                    ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Submit Review'),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 24),

        if (loading)
          const Center(child: CircularProgressIndicator(color: AppColors.primary))
        else if (comments.isEmpty)
          Center(child: Padding(padding: const EdgeInsets.all(24), child: Text('No reviews yet — be the first!', style: Theme.of(context).textTheme.bodyMedium)))
        else
          ...comments.map((c) => _CommentCard(c)),
      ]),
    );
  }
}

class _CommentCard extends StatelessWidget {
  final Comment comment;
  const _CommentCard(this.comment);
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.divider)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: AppColors.primaryPale,
          child: Text(
            comment.userName.isNotEmpty ? comment.userName[0].toUpperCase() : 'U',
            style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(width: 12),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(comment.userName, style: Theme.of(context).textTheme.titleMedium),
          Row(children: List.generate(5, (i) => Icon(
            i < comment.rating ? Icons.star_rounded : Icons.star_outline_rounded,
            size: 14, color: const Color(0xFFFFB800),
          ))),
        ]),
      ]),
      const SizedBox(height: 10),
      Text(comment.text, style: Theme.of(context).textTheme.bodyMedium),
    ]),
  );
}

// ── Helpers ───────────────────────────────────────────
class _Tag extends StatelessWidget {
  final String label;
  final Color color;
  const _Tag(this.label, {required this.color});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
    child: Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
  );
}

class _Stat extends StatelessWidget {
  final IconData icon;
  final String value, label;
  const _Stat(this.icon, this.value, this.label);
  @override
  Widget build(BuildContext context) => Column(children: [
    Icon(icon, color: AppColors.primary, size: 22),
    const SizedBox(height: 4),
    Text(value, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.charcoal, fontSize: 13)),
    Text(label, style: const TextStyle(color: AppColors.light, fontSize: 10)),
  ]);
}

class _TabDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  const _TabDelegate(this.tabBar);
  @override double get minExtent => tabBar.preferredSize.height + 1;
  @override double get maxExtent => tabBar.preferredSize.height + 1;
  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) =>
      Container(color: AppColors.background, child: Column(children: [tabBar, const Divider(height: 1)]));
  @override
  bool shouldRebuild(_TabDelegate old) => false;
}