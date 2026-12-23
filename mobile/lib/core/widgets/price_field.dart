import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'labeled_field.dart';

/// Kishi boshiga narx. Tizim narxni cheklamaydi, faqat son ekanini tekshiradi.
class PriceField extends StatelessWidget {
  const PriceField({required this.controller, super.key});

  /// 15 xonali son `int` va JSON'da aniq saqlanadi.
  static const _maxDigits = 15;

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return LabeledField(
      label: l10n.pricePerPerson,
      child: TextFormField(
        style: Theme.of(context).textTheme.titleLarge,
        controller: controller,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(_maxDigits),
        ],
        validator: (value) => value!.isEmpty ? l10n.fieldRequired : null,
      ),
    );
  }
}
