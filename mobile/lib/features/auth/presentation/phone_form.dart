import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/labeled_field.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/phone_number.dart';
import 'login_view_model.dart';
import 'progress_button.dart';

class PhoneForm extends ConsumerStatefulWidget {
  const PhoneForm({super.key});

  @override
  ConsumerState<PhoneForm> createState() => _PhoneFormState();
}

class _PhoneFormState extends ConsumerState<PhoneForm> {
  final _form = GlobalKey<FormState>();
  final _phone = TextEditingController();

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    ref.read(loginProvider.notifier).requestCode(parsePhone(_phone.text)!);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.section,
        children: [
          LabeledField(
            label: l10n.loginPhone,
            child: TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              autofillHints: const [AutofillHints.telephoneNumber],
              inputFormatters: [LocalPhoneFormatter()],
              decoration: InputDecoration(
                hintText: '90 123 45 67',
                prefixIcon: const _CountryCode(),
                helperText: l10n.loginHint,
              ),
              validator: (text) => parsePhone(text ?? '') == null
                  ? l10n.loginPhoneInvalid
                  : null,
              onFieldSubmitted: (_) => _submit(),
            ),
          ),
          ProgressButton(
            text: l10n.loginGetCode,
            isLoading: ref.watch(loginProvider).isLoading,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}

/// prefixText faqat maydon tanlanganda ko'rinadi, kod esa doim turishi kerak.
class _CountryCode extends StatelessWidget {
  const _CountryCode();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(
      start: AppSpacing.medium,
      end: AppSpacing.small,
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.small,
      children: [
        const Icon(Icons.phone_outlined),
        Text(uzbekCode, style: Theme.of(context).textTheme.bodyLarge),
      ],
    ),
  );
}
