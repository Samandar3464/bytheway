import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../l10n/app_localizations.dart';

const _choices = [
  Duration(minutes: 15),
  Duration(minutes: 30),
  Duration(minutes: 60),
];

/// Yo'lovchi yana qancha kutishini so'raydi. Yopilsa, `null` qaytadi.
Future<Duration?> askExtension(BuildContext context) =>
    showModalBottomSheet<Duration>(
      context: context,
      showDragHandle: true,
      useRootNavigator: true,
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.medium,
              0,
              AppSpacing.medium,
              AppSpacing.section,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.small,
              children: [
                Text(
                  l10n.extendRequestQuestion,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                for (final extra in _choices)
                  OutlinedButton(
                    onPressed: () => Navigator.pop(context, extra),
                    child: Text(l10n.minutesCount(extra.inMinutes)),
                  ),
              ],
            ),
          ),
        );
      },
    );
