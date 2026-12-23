import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/messages.dart';
import '../../../l10n/app_localizations.dart';
import 'code_form.dart';
import 'login_view_model.dart';
import 'phone_form.dart';

class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final texts = Theme.of(context).textTheme;
    final started = ref.watch(loginProvider.select((login) => login.started));
    ref.listen(loginProvider, (_, next) {
      if (next.error case final error?) showError(context, error);
    });

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.large),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.medium,
              children: [
                Text('ByTheWay', style: texts.displaySmall),
                Text(l10n.loginTitle, style: texts.titleLarge),
                const SizedBox(height: AppSpacing.medium),
                if (started == null)
                  const PhoneForm()
                else
                  CodeForm(key: ValueKey(started.id), started: started),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
