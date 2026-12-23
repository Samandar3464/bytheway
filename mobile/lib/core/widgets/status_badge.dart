import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

enum StatusTone { waiting, success, neutral, error }

/// Holat rang bilan ham, matn bilan ham aytiladi.
class StatusBadge extends StatelessWidget {
  const StatusBadge(this.text, {required this.tone, this.icon, super.key});

  final String text;
  final StatusTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final (background, foreground) = switch (tone) {
      StatusTone.waiting => (colors.price, colors.onPrice),
      StatusTone.success => (colors.success, colors.onSuccess),
      StatusTone.neutral => (colors.surfaceContainer, colors.onSurfaceVariant),
      StatusTone.error => (colors.errorContainer, colors.onErrorContainer),
    };
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.small,
        vertical: AppSpacing.tiny,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.badge),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.tiny,
        children: [
          if (icon != null) Icon(icon, size: 16, color: foreground),
          Flexible(
            child: Text(
              text,
              style: theme.textTheme.labelSmall!.copyWith(color: foreground),
            ),
          ),
        ],
      ),
    );
  }
}
