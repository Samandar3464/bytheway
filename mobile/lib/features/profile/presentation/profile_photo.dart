import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/photo/photo_source_sheet.dart';
import '../../../core/photo/user_avatar.dart';
import '../../../core/widgets/messages.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/profile.dart';
import 'profile_view_model.dart';

/// Profil rasmi. Bosilsa, qo'yish, almashtirish yoki o'chirish taklif qilinadi.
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
    final path = await choosePhoto(
      context,
      ref,
      maxSide: _maxSide,
      onRemove: widget.profile.photoId == null ? null : _remove,
    );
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
    final photoId = widget.profile.photoId;
    return Stack(
      alignment: Alignment.bottomRight,
      children: [
        GestureDetector(
          onTap: _busy ? null : _change,
          child: UserAvatar(
            name: widget.profile.firstName,
            photoId: photoId,
            size: UserAvatar.largeSize,
          ),
        ),
        IconButton.filled(
          style: IconButton.styleFrom(
            side: BorderSide(color: colors.card, width: 2),
          ),
          visualDensity: VisualDensity.compact,
          tooltip: photoId == null ? l10n.addPhoto : l10n.changePhoto,
          icon: const Icon(Icons.photo_camera_outlined, size: 18),
          onPressed: _busy ? null : _change,
        ),
      ],
    );
  }
}
