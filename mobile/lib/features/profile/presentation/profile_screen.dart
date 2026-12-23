import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/theme.dart';
import '../../../core/session/session_controller.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/messages.dart';
import '../../../l10n/app_localizations.dart';
import '../../feedback/presentation/feedback_view_models.dart';
import '../../feedback/presentation/rating_text.dart';
import '../domain/profile.dart';
import 'profile_view_model.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.profile),
        actions: [
          IconButton(
            tooltip: l10n.logout,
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
    final photoUrl = widget.profile.photoUrl;
    return Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.medium),
        children: [
          Center(
            child: CircleAvatar(
              radius: 44,
              foregroundImage: photoUrl == null ? null : NetworkImage(photoUrl),
              child: const Icon(Icons.person, size: 44),
            ),
          ),
          const SizedBox(height: AppSpacing.medium),
          ListTile(
            leading: const Icon(Icons.phone),
            title: Text(widget.profile.phone),
            subtitle: Text(l10n.phone),
          ),
          const _MyRating(),
          const SizedBox(height: AppSpacing.small),
          TextFormField(
            controller: _name,
            maxLength: 100,
            decoration: InputDecoration(labelText: l10n.name),
            validator: (value) =>
                value!.trim().isEmpty ? l10n.fieldRequired : null,
          ),
          const SizedBox(height: AppSpacing.small),
          DropdownButtonFormField(
            initialValue: _language,
            decoration: InputDecoration(labelText: l10n.language),
            items: [
              for (final language in ProfileLanguage.values)
                DropdownMenuItem(value: language, child: Text(language.title)),
            ],
            onChanged: (value) => _language = value!,
          ),
          const SizedBox(height: AppSpacing.medium),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(l10n.save),
          ),
          const SizedBox(height: AppSpacing.large),
          OutlinedButton.icon(
            icon: const Icon(Icons.directions_car),
            label: Text(l10n.becomeDriver),
            onPressed: () => context.push(Routes.driver),
          ),
          const SizedBox(height: AppSpacing.medium),
          TextButton(
            onPressed: () => launchUrl(_mapTerms),
            child: Text(l10n.mapTerms),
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
    if (!rating.hasValue) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    return ListTile(
      leading: const Icon(Icons.star),
      title: Text(ratingText(l10n, rating.value)),
      subtitle: Text(l10n.rating),
    );
  }
}
