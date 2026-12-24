import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// OpenStreetMap litsenziyasi joy nomlari manbasini ko'rsatishni so'raydi.
class AddressSource extends StatelessWidget {
  const AddressSource({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      AppLocalizations.of(context).addressSource,
      style: theme.textTheme.labelSmall!.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
