import 'package:material_ui/material_ui.dart';

import '../models/packing_template.dart';
import '../services/template_catalog.dart';

/// Bottom sheet allowing the user to pick a built-in starter template to copy
/// into the active trip's packing list.
class TemplatePickerSheet extends StatelessWidget {
  const TemplatePickerSheet({
    super.key,
    required this.onSelectTemplate,
  });

  final ValueChanged<PackingTemplate> onSelectTemplate;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Choose a starter template',
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              Text(
                'Copies starter items into your list. You can edit or remove them freely afterward.',
                style: textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 14),
              for (final template in TemplateCatalog.templates) ...[
                Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    leading: CircleAvatar(
                      backgroundColor: scheme.primaryContainer,
                      foregroundColor: scheme.onPrimaryContainer,
                      child: const Icon(Icons.checklist),
                    ),
                    title: Text(
                      template.name,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 2),
                        Text(template.description),
                        const SizedBox(height: 4),
                        Text(
                          '${template.items.length} items · ${template.categories.length} categories',
                          style: textTheme.labelSmall?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    trailing: const Icon(Icons.add_circle_outline),
                    onTap: () {
                      Navigator.of(context).pop();
                      onSelectTemplate(template);
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
