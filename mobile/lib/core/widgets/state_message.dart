import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

/// Bo'sh yoki xato holat: belgi, sarlavha, izoh va bitta amal.
class StateMessage extends StatelessWidget {
  const StateMessage({
    required this.icon,
    required this.title,
    this.hint,
    this.action,
    this.isError = false,
    super.key,
  });

  static const _iconBoxSize = 80.0;

  final IconData icon;
  final String title;
  final String? hint;
  final Widget? action;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.large),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: _iconBoxSize / 2,
              backgroundColor: isError
                  ? colors.errorContainer
                  : colors.primaryContainer,
              foregroundColor: isError
                  ? colors.onErrorContainer
                  : colors.onPrimaryContainer,
              child: Icon(icon, size: _iconBoxSize / 2),
            ),
            const SizedBox(height: AppSpacing.section),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            if (hint case final hint?) ...[
              const SizedBox(height: AppSpacing.tiny),
              Text(
                hint,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium!.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
            if (action case final action?) ...[
              const SizedBox(height: AppSpacing.section),
              action,
            ],
          ],
        ),
      ),
    );
  }
}
