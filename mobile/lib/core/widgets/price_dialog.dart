import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'price_field.dart';

/// Narx so'raydi. Bekor qilinsa, `null` qaytadi.
Future<int?> askPrice(BuildContext context, {required int initial}) =>
    showDialog<int>(
      context: context,
      builder: (_) => _PriceDialog(initial: initial),
    );

class _PriceDialog extends StatefulWidget {
  const _PriceDialog({required this.initial});

  final int initial;

  @override
  State<_PriceDialog> createState() => _PriceDialogState();
}

class _PriceDialogState extends State<_PriceDialog> {
  final _form = GlobalKey<FormState>();
  late final _price = TextEditingController(text: '${widget.initial}');

  @override
  void dispose() {
    _price.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop(context, int.parse(_price.text));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.offerPrice),
      content: Form(
        key: _form,
        child: PriceField(controller: _price),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.back),
        ),
        TextButton(onPressed: _submit, child: Text(l10n.submit)),
      ],
    );
  }
}
