import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/language/language_controller.dart';
import '../../../core/session/session_controller.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/profile.dart';
import 'details_form.dart';

/// Birinchi kirishdan keyin. To'ldirilmaguncha ilovaning boshqa joyi ochilmaydi.
class RegistrationScreen extends ConsumerWidget {
  const RegistrationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final texts = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        actions: [
          TextButton(
            onPressed: ref.read(sessionProvider.notifier).end,
            child: Text(l10n.logout),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.medium),
        children: [
          Text(l10n.registrationTitle, style: texts.headlineMedium),
          const SizedBox(height: AppSpacing.small),
          Text(l10n.registrationHint, style: texts.bodyLarge),
          const SizedBox(height: AppSpacing.section),
          DetailsForm(
            // Telegram'dagi ism taxallus bo'lishi mumkin, odam o'zi yozadi.
            initial: PersonalDetails(language: ref.read(languageProvider)),
            submitText: l10n.continueText,
            onLanguageChanged: ref.read(languageProvider.notifier).choose,
          ),
        ],
      ),
    );
  }
}
