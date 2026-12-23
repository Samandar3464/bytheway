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
import '../../../core/widgets/labeled_field.dart';
import '../../../core/widgets/messages.dart';
import '../../../l10n/app_localizations.dart';
import '../../feedback/presentation/feedback_view_models.dart';
import '../../feedback/presentation/rating_line.dart';
import '../domain/profile.dart';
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

class _ProfileForm extends ConsumerStatefulWidget {
  const _ProfileForm({required this.profile});

  final Profile profile;

  @override
  ConsumerState<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<_ProfileForm> {
  /// Bepul MapKit shartiga ko'ra havola ilovada ko'rinishi kerak.
  static final _mapTerms = Uri.parse(
    'https://yandex.ru/legal/maps_termsofuse/',
  );

  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.profile.name);
  late ProfileLanguage _language = widget.profile.language;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(profileProvider.notifier)
          .save(name: _name.text.trim(), language: _language);
      if (mounted) showMessage(context, AppLocalizations.of(context).saved);
    } on Exception catch (error) {
      if (mounted) showError(context, error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.medium),
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.medium,
            children: [
              _AccountCard(profile: widget.profile),
              AppCard(
                children: [
                  LabeledField(
                    label: l10n.name,
                    child: TextFormField(
                      controller: _name,
                      maxLength: 100,
                      validator: (value) =>
                          value!.trim().isEmpty ? l10n.fieldRequired : null,
                    ),
                  ),
                  LabeledField(
                    label: l10n.language,
                    child: _LanguagePicker(
                      selected: _language,
                      onChanged: (language) =>
                          setState(() => _language = language),
                    ),
                  ),
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    child: Text(l10n.save),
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
      ),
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
        Row(
          spacing: AppSpacing.cardGap,
          children: [
            if (profile.photoUrl case final url?)
              CircleAvatar(foregroundImage: NetworkImage(url)),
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

class _LanguagePicker extends StatelessWidget {
  const _LanguagePicker({required this.selected, required this.onChanged});

  final ProfileLanguage selected;
  final ValueChanged<ProfileLanguage> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    spacing: AppSpacing.small,
    children: [
      for (final language in ProfileLanguage.values)
        Expanded(child: _option(context, language)),
    ],
  );

  Widget _option(BuildContext context, ProfileLanguage language) {
    final colors = Theme.of(context).colorScheme;
    final isSelected = language == selected;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: isSelected,
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.badge),
          ),
          side: isSelected ? BorderSide(color: colors.primary) : null,
          backgroundColor: isSelected ? colors.primaryContainer : null,
          foregroundColor: isSelected
              ? colors.onPrimaryContainer
              : colors.onSurfaceVariant,
        ),
        icon: isSelected ? const Icon(Icons.check, size: 18) : null,
        label: Text(language.title),
        onPressed: () => onChanged(language),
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
