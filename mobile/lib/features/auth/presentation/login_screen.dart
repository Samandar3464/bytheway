import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/messages.dart';
import '../../../l10n/app_localizations.dart';
import 'login_view_model.dart';

class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final texts = Theme.of(context).textTheme;
    final isLoading = ref.watch(loginProvider).isLoading;
    ref.listen(loginProvider, (_, next) {
      if (next case AsyncError(:final error)) showError(context, error);
    });

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.large),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.medium,
            children: [
              const Spacer(),
              Text('ByTheWay', style: texts.displaySmall),
              Text(l10n.loginTitle, style: texts.titleLarge),
              const Spacer(),
              FilledButton(
                onPressed: isLoading
                    ? null
                    : ref.read(loginProvider.notifier).signIn,
                child: isLoading
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.loginButton),
              ),
              Text(
                l10n.loginHint,
                style: texts.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
