import 'package:flutter/material.dart';
import '../../models/recipe_model.dart';
import '../../services/recipe_service.dart';
import '../../utils/app_theme.dart';
import '../../widgets/recipe_card.dart';
import '../../widgets/loading_widget.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _ctrl = TextEditingController();
  final _focusNode = FocusNode();
  final _service = RecipeService();

  List<Recipe> _results = [];
  bool _searching = false;
  bool _hasSearched = false;

  String? _selectedCuisine;
  String? _selectedDifficulty;
  final Set<String> _dietary = {};

  static const _cuisines = ['All', 'Italian', 'Asian', 'Mexican', 'Mediterranean', 'American', 'Indian', 'French'];
  static const _difficulties = ['All', 'Easy', 'Medium', 'Hard'];
  static const _dietaryOpts = ['Vegan', 'Vegetarian', 'Gluten-Free', 'Dairy-Free', 'Keto', 'Paleo'];

  bool get _hasFilters =>
      (_selectedCuisine != null && _selectedCuisine != 'All') ||
      (_selectedDifficulty != null && _selectedDifficulty != 'All') ||
      _dietary.isNotEmpty;

  Future<void> _search() async {
    _focusNode.unfocus();
    setState(() { _searching = true; _hasSearched = true; });
    try {
      final q = _ctrl.text.trim();
      List<Recipe> results;
      if (q.isEmpty) {
        results = await _service.filter(
          cuisineType: _selectedCuisine,
          difficulty: _selectedDifficulty,
          dietaryTags: _dietary.isEmpty ? null : _dietary.toList(),
        );
      } else {
        results = await _service.search(q);
        // Client-side filter after text search
        if (_selectedCuisine != null && _selectedCuisine != 'All') {
          results = results.where((r) => r.cuisineType == _selectedCuisine).toList();
        }
        if (_selectedDifficulty != null && _selectedDifficulty != 'All') {
          results = results.where((r) => r.difficulty == _selectedDifficulty).toList();
        }
        if (_dietary.isNotEmpty) {
          results = results.where((r) => _dietary.every((t) => r.dietaryTags.contains(t))).toList();
        }
      }
      if (mounted) setState(() { _results = results; _searching = false; });
    } catch (e) {
      if (mounted) setState(() { _results = []; _searching = false; });
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Text('Search Recipes', style: Theme.of(context).textTheme.displaySmall)),

        // Search bar + filter button
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(children: [
            Expanded(
              child: TextField(
                controller: _ctrl,
                focusNode: _focusNode,
                onSubmitted: (_) => _search(),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Recipes, ingredients, cuisine...',
                  prefixIcon: const Icon(Icons.search, color: AppColors.light),
                  suffixIcon: _ctrl.text.isNotEmpty
                      ? IconButton(icon: const Icon(Icons.clear, color: AppColors.light, size: 18),
                          onPressed: () { _ctrl.clear(); setState(() { _results = []; _hasSearched = false; }); })
                      : null,
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(width: 12),
            GestureDetector(
              onTap: () => _showFilters(context),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 52, height: 52,
                decoration: BoxDecoration(
                  color: _hasFilters ? AppColors.primary : AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _hasFilters ? AppColors.primary : AppColors.divider),
                ),
                child: Icon(Icons.tune, color: _hasFilters ? Colors.white : AppColors.mid),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 12),

        // Active filter chips
        if (_hasFilters)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(children: [
              if (_selectedCuisine != null && _selectedCuisine != 'All')
                _Chip(label: _selectedCuisine!, onRemove: () { setState(() => _selectedCuisine = null); if (_hasSearched) _search(); }),
              if (_selectedDifficulty != null && _selectedDifficulty != 'All')
                _Chip(label: _selectedDifficulty!, onRemove: () { setState(() => _selectedDifficulty = null); if (_hasSearched) _search(); }),
              ..._dietary.map((t) => _Chip(label: t, onRemove: () { setState(() => _dietary.remove(t)); if (_hasSearched) _search(); })),
              TextButton(
                onPressed: () { setState(() { _selectedCuisine = null; _selectedDifficulty = null; _dietary.clear(); }); if (_hasSearched) _search(); },
                style: TextButton.styleFrom(padding: EdgeInsets.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                child: const Text('Clear all', style: TextStyle(color: AppColors.error, fontSize: 12)),
              ),
            ]),
          ),

        // Search button
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _searching ? null : _search,
              icon: _searching
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Icon(Icons.search, size: 18),
              label: Text(_searching ? 'Searching...' : 'Search'),
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
            ),
          ),
        ),

        // Results
        Expanded(child: !_hasSearched
            ? const EmptyState(icon: Icons.search, title: 'Find your next meal', subtitle: 'Search by name, ingredient or cuisine')
            : _searching
                ? const LoadingOverlay()
                : _results.isEmpty
                    ? const EmptyState(icon: Icons.no_meals_outlined, title: 'No recipes found', subtitle: 'Try different keywords or filters')
                    : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Padding(padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                            child: Text('${_results.length} result${_results.length == 1 ? '' : 's'} found', style: Theme.of(context).textTheme.bodySmall)),
                        Expanded(child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: _results.length,
                          itemBuilder: (_, i) => Padding(padding: const EdgeInsets.only(bottom: 12), child: RecipeListCard(recipe: _results[i])),
                        )),
                      ])),
      ])),
    );
  }

  void _showFilters(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setM) => DraggableScrollableSheet(
          initialChildSize: 0.72, minChildSize: 0.5, maxChildSize: 0.95, expand: false,
          builder: (_, controller) => Column(children: [
            Container(margin: const EdgeInsets.only(top: 12, bottom: 4), width: 40, height: 4,
                decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(2))),
            Padding(padding: const EdgeInsets.fromLTRB(20, 12, 20, 0), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Filter Recipes', style: Theme.of(context).textTheme.headlineMedium),
              TextButton(onPressed: () => setM(() { _selectedCuisine = null; _selectedDifficulty = null; _dietary.clear(); }),
                  child: const Text('Reset', style: TextStyle(color: AppColors.primary))),
            ])),
            Expanded(child: ListView(controller: controller, padding: const EdgeInsets.all(20), children: [
              Text('Cuisine', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              Wrap(spacing: 8, runSpacing: 8, children: _cuisines.map((c) => ChoiceChip(
                label: Text(c),
                selected: _selectedCuisine == c,
                onSelected: (v) => setM(() => _selectedCuisine = v ? c : null),
                selectedColor: AppColors.primaryPale,
                labelStyle: TextStyle(color: _selectedCuisine == c ? AppColors.primary : AppColors.mid,
                    fontWeight: _selectedCuisine == c ? FontWeight.w600 : FontWeight.w400),
              )).toList()),
              const SizedBox(height: 24),

              Text('Difficulty', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              Wrap(spacing: 8, runSpacing: 8, children: _difficulties.map((d) => ChoiceChip(
                label: Text(d),
                selected: _selectedDifficulty == d,
                onSelected: (v) => setM(() => _selectedDifficulty = v ? d : null),
                selectedColor: AppColors.primaryPale,
                labelStyle: TextStyle(color: _selectedDifficulty == d ? AppColors.primary : AppColors.mid,
                    fontWeight: _selectedDifficulty == d ? FontWeight.w600 : FontWeight.w400),
              )).toList()),
              const SizedBox(height: 24),

              Text('Dietary Preferences', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              Wrap(spacing: 8, runSpacing: 8, children: _dietaryOpts.map((d) => FilterChip(
                label: Text(d),
                selected: _dietary.contains(d),
                onSelected: (v) => setM(() => v ? _dietary.add(d) : _dietary.remove(d)),
                selectedColor: AppColors.primaryPale,
                checkmarkColor: AppColors.primary,
                labelStyle: TextStyle(color: _dietary.contains(d) ? AppColors.primary : AppColors.mid),
              )).toList()),
              const SizedBox(height: 32),
              SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () { Navigator.pop(ctx); _search(); }, child: const Text('Apply Filters'))),
              const SizedBox(height: 20),
            ])),
          ]),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final VoidCallback onRemove;
  const _Chip({required this.label, required this.onRemove});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(right: 8),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(color: AppColors.primaryPale, borderRadius: BorderRadius.circular(20)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Text(label, style: const TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.w500)),
      const SizedBox(width: 6),
      GestureDetector(onTap: onRemove, child: const Icon(Icons.close, size: 14, color: AppColors.primary)),
    ]),
  );
}