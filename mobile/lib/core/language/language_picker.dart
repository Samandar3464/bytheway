import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import 'app_language.dart';

class LanguagePicker extends StatelessWidget {
  const LanguagePicker({
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final AppLanguage selected;
  final ValueChanged<AppLanguage> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    spacing: AppSpacing.small,
    children: [
      for (final language in AppLanguage.values)
        Expanded(child: _option(context, language)),
    ],
  );

  Widget _option(BuildContext context, AppLanguage language) {
    final colors = Theme.of(context).colorScheme;
    final isSelected = language == selected;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: isSelected,
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.badge),
          ),
          side: isSelected ? BorderSide(color: colors.primary) : null,
          backgroundColor: isSelected ? colors.primaryContainer : null,
          foregroundColor: isSelected
              ? colors.onPrimaryContainer
              : colors.onSurfaceVariant,
        ),
        icon: isSelected ? const Icon(Icons.check, size: 18) : null,
        label: Text(language.title),
        onPressed: () => onChanged(language),
      ),
    );
  }
}
