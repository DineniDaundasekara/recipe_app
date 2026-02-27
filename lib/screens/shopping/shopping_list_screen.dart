import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/recipe_model.dart';
import '../../services/app_provider.dart';
import '../../services/shopping_service.dart';
import '../../utils/app_theme.dart';
import '../../widgets/loading_widget.dart';

class ShoppingListScreen extends StatefulWidget {
  const ShoppingListScreen({super.key});
  @override
  State<ShoppingListScreen> createState() => _ShoppingListScreenState();
}

class _ShoppingListScreenState extends State<ShoppingListScreen> {
  final _service = ShoppingService();
  List<ShoppingItem> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final items = await _service.getList();
      if (mounted) setState(() { _items = items; _loading = false; });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _toggle(String id, bool current) async {
    await _service.toggleItem(id, !current);
    await _load();
  }

  Future<void> _delete(String id) async {
    await _service.deleteItem(id);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = context.watch<AppProvider>().isLoggedIn;
    if (!isLoggedIn) {
      return const Scaffold(body: EmptyState(icon: Icons.shopping_cart_outlined, title: 'Sign in to view your shopping list'));
    }

    if (_loading) return const Scaffold(body: LoadingOverlay());

    final unchecked = _items.where((i) => !i.isChecked).toList();
    final checked = _items.where((i) => i.isChecked).toList();

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: _load,
          child: CustomScrollView(slivers: [
            // Header
            SliverToBoxAdapter(child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Shopping List', style: Theme.of(context).textTheme.displaySmall),
                const SizedBox(height: 4),
                Text(_items.isEmpty ? 'Your list is empty' : '${unchecked.length} of ${_items.length} remaining',
                    style: Theme.of(context).textTheme.bodyMedium),
              ]),
            )),

            // Progress bar
            if (_items.isNotEmpty)
              SliverToBoxAdapter(child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(
                    value: _items.isEmpty ? 0 : checked.length / _items.length,
                    minHeight: 8, backgroundColor: AppColors.divider,
                    valueColor: const AlwaysStoppedAnimation(AppColors.success),
                  )),
                  const SizedBox(height: 4),
                  Text('${checked.length}/${_items.length} done', style: Theme.of(context).textTheme.bodySmall),
                ]),
              )),

            // Action buttons
            SliverToBoxAdapter(child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(children: [
                Expanded(child: ElevatedButton.icon(
                  onPressed: () => _showAddDialog(context),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add Item'),
                  style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 12)),
                )),
                if (_items.isNotEmpty) ...[
                  const SizedBox(width: 10),
                  Expanded(child: OutlinedButton.icon(
                    onPressed: checked.isNotEmpty ? () async { await _service.clearChecked(); _load(); } : null,
                    icon: const Icon(Icons.check_circle_outline, size: 16),
                    label: const Text('Clear Done'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.success,
                      side: const BorderSide(color: AppColors.success),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  )),
                  const SizedBox(width: 10),
                  OutlinedButton(
                    onPressed: () => _confirmClearAll(context),
                    style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                        side: const BorderSide(color: AppColors.error),
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12)),
                    child: const Icon(Icons.delete_outline, size: 18),
                  ),
                ],
              ]),
            )),

            const SliverToBoxAdapter(child: SizedBox(height: 20)),

            if (_items.isEmpty)
              SliverFillRemaining(child: EmptyState(
                icon: Icons.shopping_cart_outlined,
                title: 'Your list is empty',
                subtitle: 'Add ingredients from a recipe or tap "Add Item"',
              )),

            if (unchecked.isNotEmpty) ...[
              SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: Text('To Get (${unchecked.length})', style: Theme.of(context).textTheme.titleLarge))),
              SliverList(delegate: SliverChildBuilderDelegate(
                (_, i) => _ItemTile(item: unchecked[i], onToggle: () => _toggle(unchecked[i].id, unchecked[i].isChecked), onDelete: () => _delete(unchecked[i].id)),
                childCount: unchecked.length,
              )),
            ],

            if (checked.isNotEmpty) ...[
              SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                  child: Row(children: [
                    Text('Done (${checked.length})', style: Theme.of(context).textTheme.titleLarge),
                    const Spacer(),
                    const Icon(Icons.check_circle, color: AppColors.success, size: 18),
                  ]))),
              SliverList(delegate: SliverChildBuilderDelegate(
                (_, i) => _ItemTile(item: checked[i], onToggle: () => _toggle(checked[i].id, checked[i].isChecked), onDelete: () => _delete(checked[i].id)),
                childCount: checked.length,
              )),
            ],

            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ]),
        ),
      ),
    );
  }

  Future<void> _confirmClearAll(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Clear all items?'),
        content: const Text('This will delete all items from your shopping list.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Clear All', style: TextStyle(color: AppColors.error))),
        ],
      ),
    );
    if (ok == true) { await _service.clearAll(); _load(); }
  }

  Future<void> _showAddDialog(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final qtyCtrl = TextEditingController();
    final unitCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Add Item'),
        content: Form(key: formKey, child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextFormField(
            controller: nameCtrl,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Item name', hintText: 'e.g. Tomatoes'),
            validator: (v) => (v == null || v.isEmpty) ? 'Please enter an item name' : null,
          ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: TextFormField(controller: qtyCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Qty', hintText: '2'))),
            const SizedBox(width: 12),
            Expanded(child: TextFormField(controller: unitCtrl, decoration: const InputDecoration(labelText: 'Unit', hintText: 'cups'))),
          ]),
        ])),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              await _service.addItem(name: nameCtrl.text.trim(), quantity: qtyCtrl.text.trim(), unit: unitCtrl.text.trim());
              if (context.mounted) Navigator.pop(context);
              _load();
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
    nameCtrl.dispose();
    qtyCtrl.dispose();
    unitCtrl.dispose();
  }
}

class _ItemTile extends StatelessWidget {
  final ShoppingItem item;
  final VoidCallback onToggle, onDelete;
  const _ItemTile({required this.item, required this.onToggle, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(item.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 8),
        decoration: BoxDecoration(color: AppColors.error.withOpacity(0.1), borderRadius: BorderRadius.circular(14)),
        child: const Icon(Icons.delete_outline, color: AppColors.error),
      ),
      child: Container(
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: item.isChecked ? AppColors.background : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.divider),
        ),
        child: Row(children: [
          GestureDetector(
            onTap: onToggle,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 24, height: 24,
              decoration: BoxDecoration(
                color: item.isChecked ? AppColors.success : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(color: item.isChecked ? AppColors.success : AppColors.light, width: 2),
              ),
              child: item.isChecked ? const Icon(Icons.check, size: 14, color: Colors.white) : null,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(item.name, style: TextStyle(
              color: item.isChecked ? AppColors.light : AppColors.charcoal,
              fontWeight: FontWeight.w500, fontSize: 15,
              decoration: item.isChecked ? TextDecoration.lineThrough : null,
            )),
            if (item.quantity.isNotEmpty || item.unit.isNotEmpty)
              Text('${item.quantity} ${item.unit}'.trim(), style: TextStyle(
                fontSize: 12,
                color: item.isChecked ? AppColors.light : AppColors.mid,
                decoration: item.isChecked ? TextDecoration.lineThrough : null,
              )),
            if (item.recipeName != null && item.recipeName!.isNotEmpty)
              Text('From: ${item.recipeName}', style: const TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.w500)),
          ])),
          IconButton(icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.light), onPressed: onDelete),
        ]),
      ),
    );
  }
}