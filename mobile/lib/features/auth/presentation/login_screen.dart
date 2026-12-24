import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/language/language_menu.dart';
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
        child: Column(
          children: [
            const Align(
              alignment: Alignment.centerRight,
              child: LanguageMenu(),
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.medium,
                    vertical: AppSpacing.large,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _Logo(),
                      const SizedBox(height: AppSpacing.small),
                      Text('ByTheWay', style: texts.displaySmall),
                      const SizedBox(height: AppSpacing.tiny),
                      Text(
                        l10n.loginTitle,
                        style: texts.bodyLarge!.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.large),
                      if (started == null)
                        const PhoneForm()
                      else
                        CodeForm(key: ValueKey(started.id), started: started),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

  static const _size = 48.0;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        width: _size,
        height: _size,
        decoration: BoxDecoration(
          color: colors.primaryContainer,
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: Icon(Icons.directions_car, color: colors.onPrimaryContainer),
      ),
    );
  }
}
