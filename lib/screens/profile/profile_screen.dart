import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/recipe_model.dart';
import '../../services/app_provider.dart';
import '../../services/recipe_service.dart';
import '../../utils/app_theme.dart';
import '../../widgets/recipe_card.dart';
import '../../widgets/loading_widget.dart';
import '../auth/login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final profile = provider.userProfile;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(slivers: [
          SliverToBoxAdapter(child: Column(children: [
            const SizedBox(height: 32),
            CircleAvatar(
              radius: 50,
              backgroundColor: AppColors.primaryPale,
              child: Text(profile?.initials ?? 'U',
                  style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w700, color: AppColors.primary)),
            ),
            const SizedBox(height: 16),
            Text(profile?.name ?? 'User', style: Theme.of(context).textTheme.displaySmall),
            const SizedBox(height: 4),
            Text(profile?.email ?? '', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              decoration: BoxDecoration(
                color: AppColors.primaryPale,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.primary.withOpacity(0.2)),
              ),
              child: Row(children: [
                const Icon(Icons.favorite, color: AppColors.primary, size: 22),
                const SizedBox(width: 10),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${profile?.favoriteRecipeIds.length ?? 0}',
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.primary)),
                  const Text('Saved Recipes', style: TextStyle(fontSize: 12, color: AppColors.mid)),
                ]),
              ]),
            ),
            const SizedBox(height: 24),
            const Divider(),
          ])),

          // Saved recipes
          SliverToBoxAdapter(child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Text('Saved Recipes', style: Theme.of(context).textTheme.headlineSmall),
          )),

          if (profile == null || profile.favoriteRecipeIds.isEmpty)
            SliverToBoxAdapter(child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: const EmptyState(icon: Icons.favorite_border, title: 'No saved recipes yet',
                  subtitle: 'Tap ❤️ on any recipe to save it here'),
            ))
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverList(delegate: SliverChildBuilderDelegate(
                (_, i) => _FavRecipe(recipeId: profile.favoriteRecipeIds[i]),
                childCount: profile.favoriteRecipeIds.length,
              )),
            ),

          // Settings
          SliverToBoxAdapter(child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SizedBox(height: 8),
              const Divider(),
              const SizedBox(height: 16),
              Text('Settings', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 12),
              _Tile(Icons.person_outline, 'Edit Profile', onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('Coming soon!'), behavior: SnackBarBehavior.floating));
              }),
              _Tile(Icons.notifications_outlined, 'Notifications', onTap: () {}),
              _Tile(Icons.help_outline, 'Help & Support', onTap: () {}),
              const SizedBox(height: 8),
              _Tile(Icons.logout, 'Sign Out', color: AppColors.error, onTap: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    title: const Text('Sign out?'),
                    content: const Text('Are you sure you want to sign out?'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                      TextButton(onPressed: () => Navigator.pop(context, true),
                          child: const Text('Sign Out', style: TextStyle(color: AppColors.error))),
                    ],
                  ),
                );
                if (ok == true && context.mounted) {
                  await provider.signOut();
                  Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
                }
              }),
              const SizedBox(height: 32),
              Center(child: Text('FlavourFlow v1.0.0', style: Theme.of(context).textTheme.bodySmall)),
              const SizedBox(height: 16),
            ]),
          )),
        ]),
      ),
    );
  }
}

class _FavRecipe extends StatelessWidget {
  final String recipeId;
  const _FavRecipe({required this.recipeId});
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Recipe?>(
      future: RecipeService().getById(recipeId),
      builder: (_, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Padding(padding: EdgeInsets.only(bottom: 12), child: ShimmerCard());
        }
        final r = snap.data;
        if (r == null) return const SizedBox.shrink();
        return Padding(padding: const EdgeInsets.only(bottom: 12), child: RecipeListCard(recipe: r));
      },
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color? color;
  const _Tile(this.icon, this.title, {required this.onTap, this.color});
  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.charcoal;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 42, height: 42,
        decoration: BoxDecoration(color: c.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
        child: Icon(icon, color: c, size: 20),
      ),
      title: Text(title, style: TextStyle(color: c, fontWeight: FontWeight.w500, fontSize: 15)),
      trailing: Icon(Icons.arrow_forward_ios, size: 14, color: color ?? AppColors.light),
      onTap: onTap,
    );
  }
}