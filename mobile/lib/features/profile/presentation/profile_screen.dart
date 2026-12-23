import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/theme.dart';
import '../../../core/session/session_controller.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/button_styles.dart';
import '../../../core/widgets/formats.dart';
import '../../../core/widgets/messages.dart';
import '../../../l10n/app_localizations.dart';
import '../../feedback/presentation/feedback_view_models.dart';
import '../../feedback/presentation/rating_line.dart';
import '../domain/profile.dart';
import 'details_form.dart';
import 'profile_photo.dart';
import 'profile_view_model.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.profile,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        actions: [
          IconButton(
            tooltip: l10n.logout,
            color: Theme.of(context).colorScheme.error,
            icon: const Icon(Icons.logout),
            onPressed: ref.read(sessionProvider.notifier).end,
          ),
        ],
      ),
      body: AsyncView(
        value: ref.watch(profileProvider),
        onRetry: () => ref.invalidate(profileProvider),
        builder: (profile) => _ProfileForm(profile: profile),
      ),
    );
  }
}

class _ProfileForm extends StatelessWidget {
  const _ProfileForm({required this.profile});

  /// Bepul MapKit shartiga ko'ra havola ilovada ko'rinishi kerak.
  static final _mapTerms = Uri.parse(
    'https://yandex.ru/legal/maps_termsofuse/',
  );

  final Profile profile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.medium),
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.medium,
          children: [
            _AccountCard(profile: profile),
            AppCard(
              children: [
                DetailsForm(
                  initial: profile.details,
                  submitText: l10n.save,
                  onSaved: () =>
                      showMessage(context, AppLocalizations.of(context).saved),
                ),
              ],
            ),
            FilledButton.icon(
              style: ButtonStyles.tonal(context),
              icon: const Icon(Icons.directions_car_outlined),
              label: Text(l10n.becomeDriver),
              onPressed: () => context.push(Routes.driver),
            ),
            AppCard(
              onTap: () => launchUrl(_mapTerms),
              children: [
                Row(
                  children: [
                    Expanded(child: Text(l10n.mapTerms)),
                    const Icon(Icons.open_in_new, size: 20),
                  ],
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({required this.profile});

  final Profile profile;

  @override
  Widget build(BuildContext context) {
    final texts = Theme.of(context).textTheme;
    return AppCard(
      children: [
        ProfilePhoto(profile: profile),
        const Divider(),
        Row(
          spacing: AppSpacing.cardGap,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.tiny,
                children: [
                  Text(
                    AppLocalizations.of(context).phone,
                    style: texts.labelSmall,
                  ),
                  Text(formatPhone(profile.phone), style: texts.mono),
                ],
              ),
            ),
            const _MyRating(),
          ],
        ),
      ],
    );
  }
}

/// Reyting yuklanmasa ham profil ishlayveradi.
class _MyRating extends ConsumerWidget {
  const _MyRating();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rating = ref.watch(myRatingProvider);
    return rating.hasValue ? RatingLine(rating.value) : const SizedBox.shrink();
  }
}
