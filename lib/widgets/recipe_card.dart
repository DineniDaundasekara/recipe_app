import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/recipe_model.dart';
import '../utils/app_theme.dart';
import '../utils/helpers.dart';
import '../screens/recipes/recipe_detail_screen.dart';

class HorizontalRecipeCard extends StatelessWidget {
  final Recipe recipe;
  const HorizontalRecipeCard({super.key, required this.recipe});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _open(context),
      child: Container(
        width: 200,
        margin: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.divider),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: _Img(url: recipe.imageUrl, h: 130, w: 200),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(recipe.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.charcoal, fontSize: 14)),
              const SizedBox(height: 6),
              Row(children: [
                const Icon(Icons.timer_outlined, size: 12, color: AppColors.light),
                const SizedBox(width: 3),
                Text('${recipe.totalTime} min',
                    style: const TextStyle(fontSize: 11, color: AppColors.light)),
                const Spacer(),
                const Icon(Icons.star_rounded, size: 12, color: Color(0xFFFFB800)),
                const SizedBox(width: 2),
                Text(recipe.rating.toStringAsFixed(1),
                    style: const TextStyle(fontSize: 11, color: AppColors.mid, fontWeight: FontWeight.w600)),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }

  void _open(BuildContext context) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => RecipeDetailScreen(recipe: recipe)));
}

class RecipeListCard extends StatelessWidget {
  final Recipe recipe;
  const RecipeListCard({super.key, required this.recipe});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => RecipeDetailScreen(recipe: recipe))),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.divider),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Row(children: [
          ClipRRect(
            borderRadius: const BorderRadius.horizontal(left: Radius.circular(16)),
            child: _Img(url: recipe.imageUrl, h: 100, w: 110),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(recipe.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 6),
                Row(children: [
                  _MiniTag(recipe.category),
                  const SizedBox(width: 6),
                  _MiniTag(recipe.difficulty),
                ]),
                const SizedBox(height: 6),
                Row(children: [
                  const Icon(Icons.timer_outlined, size: 13, color: AppColors.light),
                  const SizedBox(width: 4),
                  Text(Helpers.formatDuration(recipe.totalTime),
                      style: const TextStyle(fontSize: 12, color: AppColors.light)),
                  const Spacer(),
                  const Icon(Icons.star_rounded, size: 13, color: Color(0xFFFFB800)),
                  const SizedBox(width: 2),
                  Text(recipe.rating.toStringAsFixed(1),
                      style: const TextStyle(fontSize: 12, color: AppColors.mid, fontWeight: FontWeight.w600)),
                ]),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

class _Img extends StatelessWidget {
  final String url;
  final double h, w;
  const _Img({required this.url, required this.h, required this.w});

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) return _placeholder();
    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      height: h,
      width: w,
      placeholder: (_, __) => _placeholder(),
      errorWidget: (_, __, ___) => _placeholder(),
    );
  }

  Widget _placeholder() => Container(
        height: h, width: w,
        color: AppColors.primaryPale,
        child: const Icon(Icons.restaurant, color: AppColors.primary, size: 32),
      );
}

class _MiniTag extends StatelessWidget {
  final String label;
  const _MiniTag(this.label);
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(color: AppColors.primaryPale, borderRadius: BorderRadius.circular(20)),
        child: Text(label,
            style: const TextStyle(color: AppColors.primary, fontSize: 10, fontWeight: FontWeight.w500)),
      );
}