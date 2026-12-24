import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../l10n/app_localizations.dart';
import 'app_language.dart';
import 'language_controller.dart';

/// Ekran burchagidagi til tugmasi: asosiy ishdan chalg'itmaydi.
class LanguageMenu extends ConsumerWidget {
  const LanguageMenu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(languageProvider);
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    return PopupMenuButton<AppLanguage>(
      tooltip: AppLocalizations.of(context).language,
      initialValue: selected,
      position: PopupMenuPosition.under,
      onSelected: ref.read(languageProvider.notifier).choose,
      itemBuilder: (_) => [
        for (final language in AppLanguage.values)
          CheckedPopupMenuItem(
            value: language,
            checked: language == selected,
            child: Text(language.title),
          ),
      ],
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.medium),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.tiny,
          children: [
            Icon(Icons.language, size: 20, color: color),
            Text(
              selected.title,
              style: theme.textTheme.labelLarge!.copyWith(color: color),
            ),
            Icon(Icons.expand_more, size: 20, color: color),
          ],
        ),
      ),
    );
  }
}
