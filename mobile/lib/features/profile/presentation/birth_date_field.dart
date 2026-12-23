import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/formats.dart';
import '../../../core/widgets/labeled_field.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/profile.dart';

class BirthDateField extends StatelessWidget {
  const BirthDateField({
    required this.value,
    required this.onChanged,
    super.key,
  });

  static final _earliest = DateTime(1900);

  /// Kalendar shu yoshdan ochiladi, shunda yillarni kamroq varaqlashadi.
  static const _typicalAge = 30;

  final DateTime? value;
  final ValueChanged<DateTime> onChanged;

  Future<void> _pick(
    BuildContext context,
    FormFieldState<DateTime> field,
  ) async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: field.value ?? DateTime(now.year - _typicalAge),
      firstDate: _earliest,
      lastDate: DateTime(now.year, now.month, now.day - 1),
      initialDatePickerMode: DatePickerMode.year,
    );
    if (date == null || !field.mounted) return;
    field.didChange(date);
    onChanged(date);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FormField<DateTime>(
      initialValue: value,
      validator: (date) => date == null ? l10n.fieldRequired : null,
      builder: (field) {
        final date = field.value;
        return InkWell(
          onTap: () => _pick(context, field),
          child: LabeledField(
            label: l10n.birthDate,
            child: InputDecorator(
              isEmpty: date == null,
              decoration: InputDecoration(
                hintText: l10n.chooseDate,
                prefixIcon: const Icon(Icons.cake_outlined),
                errorText: field.errorText,
              ),
              child: date == null
                  ? null
                  : Text(
                      '${formatDate(date)} · '
                      '${l10n.ageYears(ageOn(DateTime.now(), date))}',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
            ),
          ),
        );
      },
    );
  }
}
