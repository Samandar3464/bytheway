import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'error_text.dart';

void showMessage(BuildContext context, String message) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));

void showError(BuildContext context, Object error) =>
    showMessage(context, errorText(AppLocalizations.of(context), error));
