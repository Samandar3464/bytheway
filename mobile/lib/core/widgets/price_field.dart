import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// Kishi boshiga narx. Tizim narxni cheklamaydi, faqat son ekanini tekshiradi.
class PriceField extends StatelessWidget {
  const PriceField({required this.controller, super.key});

  /// 15 xonali son `int` va JSON'da aniq saqlanadi.
  static const _maxDigits = 15;

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(_maxDigits),
      ],
      decoration: InputDecoration(labelText: l10n.pricePerPerson),
      validator: (value) => value!.isEmpty ? l10n.fieldRequired : null,
    );
  }
}
