import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/session/started_login.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/labeled_field.dart';
import '../../../l10n/app_localizations.dart';
import 'login_view_model.dart';
import 'progress_button.dart';

class CodeForm extends ConsumerStatefulWidget {
  const CodeForm({required this.started, super.key});

  final StartedLogin started;

  @override
  ConsumerState<CodeForm> createState() => _CodeFormState();
}

class _CodeFormState extends ConsumerState<CodeForm> {
  static const _codeLength = 6;

  final _form = GlobalKey<FormState>();
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    ref.read(loginProvider.notifier).enterCode(_code.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final login = ref.read(loginProvider.notifier);
    final codeSent = widget.started.codeSent;
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.medium,
        children: [
          AppCard(
            children: [
              Text(codeSent ? l10n.loginCodeSent : l10n.loginBotSteps),
              OutlinedButton.icon(
                onPressed: login.openBot,
                icon: const Icon(Icons.send_outlined),
                label: Text(codeSent ? l10n.loginNoCode : l10n.loginOpenBot),
              ),
            ],
          ),
          LabeledField(
            label: l10n.loginCode,
            child: TextFormField(
              controller: _code,
              keyboardType: TextInputType.number,
              autofillHints: const [AutofillHints.oneTimeCode],
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(_codeLength),
              ],
              style: Theme.of(context).textTheme.titleLarge,
              validator: (text) =>
                  text?.length == _codeLength ? null : l10n.loginCodeLength,
              onFieldSubmitted: (_) => _submit(),
            ),
          ),
          ProgressButton(
            text: l10n.loginEnter,
            isLoading: ref.watch(loginProvider).isLoading,
            onPressed: _submit,
          ),
          TextButton(
            onPressed: login.changePhone,
            child: Text(l10n.loginChangePhone),
          ),
        ],
      ),
    );
  }
}
