import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/messages.dart';
import '../../../l10n/app_localizations.dart';
import 'details_form.dart';
import 'profile_view_model.dart';

class EditProfileScreen extends ConsumerWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.personalDetails)),
      body: AsyncView(
        value: ref.watch(profileProvider),
        onRetry: () => ref.invalidate(profileProvider),
        builder: (profile) => ListView(
          padding: const EdgeInsets.all(AppSpacing.medium),
          children: [
            DetailsForm(
              initial: profile.details,
              submitText: l10n.save,
              onSaved: () {
                showMessage(context, AppLocalizations.of(context).saved);
                context.pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}
