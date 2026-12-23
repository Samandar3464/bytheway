import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/photo/photo_source_sheet.dart';
import '../../../core/photo/user_avatar.dart';
import '../../../core/widgets/messages.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/profile.dart';
import 'profile_view_model.dart';

/// Profil rasmi va uni almashtirish yoki o'chirish tugmalari.
class ProfilePhoto extends ConsumerStatefulWidget {
  const ProfilePhoto({required this.profile, super.key});

  final Profile profile;

  @override
  ConsumerState<ProfilePhoto> createState() => _ProfilePhotoState();
}

class _ProfilePhotoState extends ConsumerState<ProfilePhoto> {
  /// Server baribir 512 piksellik kvadratga keltiradi, ortiqchasi trafik.
  static const _maxSide = 1024.0;

  bool _busy = false;

  Future<void> _change() => _run(() async {
    final path = await choosePhoto(context, ref, maxSide: _maxSide);
    if (path == null || !mounted) return;
    await ref.read(profileProvider.notifier).changePhoto(path);
  });

  Future<void> _remove() =>
      _run(ref.read(profileProvider.notifier).removePhoto);

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } on Exception catch (error) {
      if (mounted) showError(context, error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final hasPhoto = widget.profile.photoId != null;
    return Row(
      spacing: AppSpacing.medium,
      children: [
        UserAvatar(
          name: widget.profile.firstName,
          photoId: widget.profile.photoId,
          size: UserAvatar.largeSize,
        ),
        Expanded(
          child: Wrap(
            spacing: AppSpacing.small,
            children: [
              TextButton.icon(
                icon: const Icon(Icons.add_a_photo_outlined),
                label: Text(hasPhoto ? l10n.changePhoto : l10n.addPhoto),
                onPressed: _busy ? null : _change,
              ),
              if (hasPhoto)
                TextButton.icon(
                  style: TextButton.styleFrom(foregroundColor: colors.error),
                  icon: const Icon(Icons.delete_outline),
                  label: Text(l10n.removePhoto),
                  onPressed: _busy ? null : _remove,
                ),
            ],
          ),
        ),
      ],
    );
  }
}
