import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

/// E'lon formasini saqlangan shablondan to'ldiradigan tugmalar.
class TemplateChips<T> extends StatelessWidget {
  const TemplateChips({
    required this.templates,
    required this.nameOf,
    required this.onSelected,
    super.key,
  });

  final List<T> templates;
  final String Function(T template) nameOf;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => templates.isEmpty
      ? const SizedBox.shrink()
      : Align(
          alignment: Alignment.centerLeft,
          child: Wrap(
            spacing: AppSpacing.small,
            children: [
              for (final template in templates)
                ActionChip(
                  avatar: const Icon(Icons.bookmark_outline),
                  label: Text(nameOf(template)),
                  onPressed: () => onSelected(template),
                ),
            ],
          ),
        );
}
