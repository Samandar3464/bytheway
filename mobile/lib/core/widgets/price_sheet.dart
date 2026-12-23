import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../l10n/app_localizations.dart';
import 'dialog_buttons.dart';
import 'price_field.dart';

/// Narx so'raydi. Bekor qilinsa, `null` qaytadi.
Future<int?> askPrice(BuildContext context, {required int initial}) =>
    showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true, // klaviatura ochilganda ham sig'adi
      showDragHandle: true,
      useRootNavigator: true,
      builder: (_) => _PriceSheet(initial: initial),
    );

class _PriceSheet extends StatefulWidget {
  const _PriceSheet({required this.initial});

  final int initial;

  @override
  State<_PriceSheet> createState() => _PriceSheetState();
}

class _PriceSheetState extends State<_PriceSheet> {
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
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.medium,
            0,
            AppSpacing.medium,
            AppSpacing.section,
          ),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.section,
              children: [
                Text(
                  l10n.offerPrice,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                PriceField(controller: _price),
                DialogButtons(submitText: l10n.submit, onSubmit: _submit),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
