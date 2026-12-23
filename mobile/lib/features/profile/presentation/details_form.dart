import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/language/app_language.dart';
import '../../../core/language/language_picker.dart';
import '../../../core/widgets/labeled_field.dart';
import '../../../core/widgets/messages.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/profile.dart';
import 'birth_date_field.dart';
import 'profile_view_model.dart';

/// Ism, familiya, tug'ilgan sana va til. Ro'yxatdan o'tishda ham, profilni
/// o'zgartirishda ham shu shakl ishlatiladi.
class DetailsForm extends ConsumerStatefulWidget {
  const DetailsForm({
    required this.initial,
    required this.submitText,
    this.onSaved,
    this.onLanguageChanged,
    super.key,
  });

  final PersonalDetails initial;
  final String submitText;
  final VoidCallback? onSaved;
  final ValueChanged<AppLanguage>? onLanguageChanged;

  @override
  ConsumerState<DetailsForm> createState() => _DetailsFormState();
}

class _DetailsFormState extends ConsumerState<DetailsForm> {
  static const _maxNameLength = 100;

  final _form = GlobalKey<FormState>();
  late final _firstName = TextEditingController(text: widget.initial.firstName);
  late final _lastName = TextEditingController(text: widget.initial.lastName);
  late DateTime? _birthDate = widget.initial.birthDate;
  late AppLanguage _language = widget.initial.language;
  bool _saving = false;

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(profileProvider.notifier)
          .save(
            PersonalDetails(
              firstName: _firstName.text.trim(),
              lastName: _lastName.text.trim(),
              birthDate: _birthDate,
              language: _language,
            ),
          );
      if (mounted) widget.onSaved?.call();
    } on Exception catch (error) {
      if (mounted) showError(context, error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _changeLanguage(AppLanguage language) {
    setState(() => _language = language);
    widget.onLanguageChanged?.call(language);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.medium,
        children: [
          _nameField(l10n.firstName, _firstName, AutofillHints.givenName),
          _nameField(l10n.lastName, _lastName, AutofillHints.familyName),
          BirthDateField(
            value: _birthDate,
            onChanged: (date) => setState(() => _birthDate = date),
          ),
          LabeledField(
            label: l10n.language,
            child: LanguagePicker(
              selected: _language,
              onChanged: _changeLanguage,
            ),
          ),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(widget.submitText),
          ),
        ],
      ),
    );
  }

  Widget _nameField(
    String label,
    TextEditingController controller,
    String autofillHint,
  ) => LabeledField(
    label: label,
    child: TextFormField(
      controller: controller,
      textCapitalization: TextCapitalization.words,
      autofillHints: [autofillHint],
      textInputAction: TextInputAction.next,
      inputFormatters: [LengthLimitingTextInputFormatter(_maxNameLength)],
      validator: (value) => value!.trim().isEmpty
          ? AppLocalizations.of(context).fieldRequired
          : null,
    ),
  );
}
