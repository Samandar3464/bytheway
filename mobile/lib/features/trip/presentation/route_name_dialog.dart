import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/dialog_buttons.dart';
import '../../../core/widgets/labeled_field.dart';
import '../../../l10n/app_localizations.dart';

/// Bekor qilinsa yoki nom yozilmasa, `null` qaytadi.
Future<String?> showRouteNameDialog(BuildContext context) async {
  final name = await showDialog<String>(
    context: context,
    builder: (_) => const _RouteNameDialog(),
  );
  return name == null || name.trim().isEmpty ? null : name.trim();
}

class _RouteNameDialog extends StatefulWidget {
  const _RouteNameDialog();

  @override
  State<_RouteNameDialog> createState() => _RouteNameDialogState();
}

class _RouteNameDialogState extends State<_RouteNameDialog> {
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.saveRoute),
      content: DialogContent(
        child: LabeledField(
          label: l10n.routeName,
          child: TextField(controller: _name, autofocus: true, maxLength: 60),
        ),
      ),
      actions: [
        DialogButtons(
          submitText: l10n.save,
          onSubmit: () => Navigator.pop(context, _name.text),
        ),
      ],
    );
  }
}
