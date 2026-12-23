import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../l10n/app_localizations.dart';
import 'one_line_text.dart';

/// Oynaning pastidagi teng ikki tugma: "Orqaga" va asosiy amal.
class DialogButtons extends StatelessWidget {
  const DialogButtons({
    required this.submitText,
    required this.onSubmit,
    this.isDestructive = false,
    super.key,
  });

  final String submitText;
  final VoidCallback? onSubmit;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      spacing: AppSpacing.small,
      children: [
        Expanded(
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(minimumSize: const Size(0, 52)),
            onPressed: () => Navigator.pop(context),
            child: OneLineText(AppLocalizations.of(context).back),
          ),
        ),
        Expanded(
          child: FilledButton(
            style: isDestructive
                ? FilledButton.styleFrom(
                    backgroundColor: colors.error,
                    foregroundColor: colors.onError,
                  )
                : null,
            onPressed: onSubmit,
            child: OneLineText(submitText),
          ),
        ),
      ],
    );
  }
}

/// Oyna telefonda ekran enini to'ldiradi, planshetda esa cho'zilib ketmaydi.
class DialogContent extends StatelessWidget {
  const DialogContent({required this.child, super.key});

  static const _maxWidth = 400.0;

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      SizedBox(width: _maxWidth, child: child);
}
