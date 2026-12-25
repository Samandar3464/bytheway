import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'dialog_buttons.dart';

/// Qaytarib bo'lmaydigan bekor qilishdan oldin so'raydi.
Future<bool> confirmCancel(
  BuildContext context, {
  required String question,
  required String hint,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (_) => _CancelDialog(question: question, hint: hint),
    ) ??
    false;

class _CancelDialog extends StatelessWidget {
  const _CancelDialog({required this.question, required this.hint});

  final String question;
  final String hint;

  @override
  Widget build(BuildContext context) => AlertDialog(
    icon: Icon(Icons.warning_amber, color: Theme.of(context).colorScheme.error),
    title: Text(question, textAlign: TextAlign.center),
    content: DialogContent(child: Text(hint, textAlign: TextAlign.center)),
    actions: [
      DialogButtons(
        submitText: AppLocalizations.of(context).confirmCancel,
        isDestructive: true,
        onSubmit: () => Navigator.pop(context, true),
      ),
    ],
  );
}
