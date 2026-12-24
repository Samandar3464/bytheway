import 'package:material_ui/material_ui.dart';

import 'dialog_buttons.dart';
import 'labeled_field.dart';
import '../../l10n/app_localizations.dart';

/// Bekor qilinsa yoki nom yozilmasa, `null` qaytadi.
Future<String?> showTemplateNameDialog(BuildContext context) async {
  final name = await showDialog<String>(
    context: context,
    builder: (_) => const _TemplateNameDialog(),
  );
  return name == null || name.trim().isEmpty ? null : name.trim();
}

class _TemplateNameDialog extends StatefulWidget {
  const _TemplateNameDialog();

  @override
  State<_TemplateNameDialog> createState() => _TemplateNameDialogState();
}

class _TemplateNameDialogState extends State<_TemplateNameDialog> {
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
      title: Text(l10n.saveTemplate),
      content: DialogContent(
        child: LabeledField(
          label: l10n.templateName,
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
