import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/theme.dart';
import '../../../core/session/session_controller.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/formats.dart';
import '../../../l10n/app_localizations.dart';
import '../../feedback/presentation/feedback_view_models.dart';
import '../../feedback/presentation/rating_line.dart';
import '../domain/profile.dart';
import 'profile_photo.dart';
import 'profile_view_model.dart';
import 'role_card.dart';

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
        builder: (profile) => _ProfileView(profile: profile),
      ),
    );
  }
}

class _ProfileView extends StatelessWidget {
  const _ProfileView({required this.profile});

  final Profile profile;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(AppSpacing.medium),
    children: [
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.medium,
        children: [
          _Header(profile: profile),
          const RoleCard(),
          _DetailsCard(profile: profile),
        ],
      ),
    ],
  );
}

class _Header extends StatelessWidget {
  const _Header({required this.profile});

  final Profile profile;

  @override
  Widget build(BuildContext context) => Column(
    spacing: AppSpacing.small,
    children: [
      ProfilePhoto(profile: profile),
      Text(
        profile.fullName,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.headlineSmall,
      ),
      const _MyRating(),
    ],
  );
}

class _DetailsCard extends StatelessWidget {
  const _DetailsCard({required this.profile});

  final Profile profile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final birthDate = profile.birthDate;
    return AppCard(
      children: [
        _DetailLine(
          icon: Icons.phone_outlined,
          label: l10n.phone,
          value: formatPhone(profile.phone),
        ),
        if (birthDate != null)
          _DetailLine(
            icon: Icons.cake_outlined,
            label: l10n.birthDate,
            value:
                '${formatDate(birthDate)} · '
                '${l10n.ageYears(ageOn(DateTime.now(), birthDate))}',
          ),
        _DetailLine(
          icon: Icons.language,
          label: l10n.language,
          value: profile.language.title,
        ),
        OutlinedButton.icon(
          icon: const Icon(Icons.edit_outlined),
          label: Text(l10n.edit),
          onPressed: () => context.push(Routes.editProfile),
        ),
      ],
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return MergeSemantics(
      child: Row(
        spacing: AppSpacing.medium,
        children: [
          Icon(icon, color: muted),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelSmall!.copyWith(color: muted),
                ),
                Text(value, style: theme.textTheme.bodyLarge),
              ],
            ),
          ),
        ],
      ),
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
