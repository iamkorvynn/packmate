import 'package:material_ui/material_ui.dart';

import '../models/item_priority.dart';
import '../models/packing_category.dart';
import '../models/packing_item.dart';
import '../models/packing_list.dart';
import '../services/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/confirmation_dialog.dart';
import '../widgets/packing_category_icon.dart';

/// Form screen for adding or editing a [PackingItem].
///
/// Uses [SingleChildScrollView] + [Column] rather than [ListView] so every
/// field is validated on save even when scrolled.
class AddEditPackingItemScreen extends StatefulWidget {
  const AddEditPackingItemScreen({
    super.key,
    required this.controller,
    required this.tripId,
    required this.lists,
    required this.initialListId,
    this.existingItem,
  });

  final AppController controller;
  final int tripId;
  final List<PackingList> lists;
  final int initialListId;
  final PackingItem? existingItem;

  bool get isEditing => existingItem != null;

  @override
  State<AddEditPackingItemScreen> createState() =>
      _AddEditPackingItemScreenState();
}

class _AddEditPackingItemScreenState extends State<AddEditPackingItemScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _quantityController;

  late int _selectedListId;
  late PackingCategory _category;
  late ItemPriority _priority;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final item = widget.existingItem;
    _nameController = TextEditingController(text: item?.name ?? '');
    _quantityController = TextEditingController(
      text: '${item?.quantity ?? 1}',
    );
    _selectedListId = item?.listId ?? widget.initialListId;
    _category = item?.category ?? PackingCategory.clothes;
    _priority = item?.priority ?? ItemPriority.essential;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  void _stepQuantity(int delta) {
    final current = int.tryParse(_quantityController.text.trim()) ?? 1;
    final next = (current + delta).clamp(1, 999);
    setState(() {
      _quantityController.text = '$next';
    });
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final parsedQty = int.parse(_quantityController.text.trim());

    setState(() => _saving = true);
    try {
      final candidate = (widget.existingItem ??
              PackingItem(
                listId: _selectedListId,
                tripId: widget.tripId,
                name: _nameController.text,
              ))
          .copyWith(
            listId: _selectedListId,
            name: _nameController.text,
            category: _category,
            quantity: parsedQty,
            priority: _priority,
          );

      final saved = widget.isEditing
          ? await widget.controller.updatePackingItem(candidate)
          : await widget.controller.addPackingItem(candidate);

      if (mounted) {
        Navigator.of(context).pop(saved);
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  Future<void> _deleteItem() async {
    final item = widget.existingItem;
    if (item?.id == null) return;
    final confirmed = await showConfirmationDialog(
      context: context,
      title: 'Delete item?',
      message: 'Remove "${item!.name}" from this packing list?',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!confirmed) return;

    await widget.controller.deletePackingItem(item.id!);
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Item' : 'Add Packing Item'),
        actions: [
          if (widget.isEditing)
            IconButton(
              key: const Key('delete_item_button'),
              tooltip: 'Delete item',
              icon: const Icon(Icons.delete_outline),
              onPressed: _saving ? null : _deleteItem,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                key: const Key('item_name_field'),
                controller: _nameController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Item name',
                  hintText: 'e.g. Passport, Merino T-shirts',
                  prefixIcon: Icon(Icons.inventory_2_outlined),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Item name is required.';
                  }
                  return null;
                },
              ),
              if (widget.lists.length > 1) ...[
                const SizedBox(height: 16),
                DropdownButtonFormField<int>(
                  key: const Key('item_list_dropdown'),
                  initialValue: _selectedListId,
                  decoration: const InputDecoration(
                    labelText: 'Packing list',
                    prefixIcon: Icon(Icons.checklist),
                  ),
                  items: [
                    for (final list in widget.lists)
                      DropdownMenuItem(
                        value: list.id,
                        child: Text(list.name),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedListId = value);
                    }
                  },
                ),
              ],
              const SizedBox(height: 18),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Category',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final category in PackingCategory.values)
                            ChoiceChip(
                              avatar: PackingCategoryDot(
                                category: category,
                                size: 9,
                              ),
                              label: Text(category.label),
                              selected: _category == category,
                              onSelected: (_) =>
                                  setState(() => _category = category),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Quantity',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          IconButton.outlined(
                            key: const Key('qty_decrement_button'),
                            tooltip: 'Decrease quantity',
                            onPressed: () => _stepQuantity(-1),
                            icon: const Icon(Icons.remove),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextFormField(
                              key: const Key('item_quantity_field'),
                              controller: _quantityController,
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.center,
                              validator: (value) {
                                final parsed = int.tryParse(
                                  (value ?? '').trim(),
                                );
                                if (parsed == null || parsed < 1) {
                                  return 'Quantity must be at least 1.';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton.filled(
                            key: const Key('qty_increment_button'),
                            tooltip: 'Increase quantity',
                            onPressed: () => _stepQuantity(1),
                            icon: const Icon(Icons.add),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Priority',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final priority in ItemPriority.values)
                            ChoiceChip(
                              avatar: Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: priority == ItemPriority.essential
                                      ? AppTheme.sunsetAmber
                                      : AppTheme.tealPrimary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              label: Text(priority.label),
                              selected: _priority == priority,
                              onSelected: (_) =>
                                  setState(() => _priority = priority),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),
              FilledButton.icon(
                key: const Key('save_item_button'),
                onPressed: _saving ? null : _save,
                icon: const Icon(Icons.check),
                label: Text(widget.isEditing ? 'Save Changes' : 'Add Item'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
