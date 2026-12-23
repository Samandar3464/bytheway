import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'photo_picker.dart';

/// Kamera yoki galereyani tanlatib, rasm yo'lini qaytaradi. Foydalanuvchi
/// bekor qilsa `null`. [onRemove] berilsa, o'chirish ham taklif qilinadi.
Future<String?> choosePhoto(
  BuildContext context,
  WidgetRef ref, {
  required double maxSide,
  VoidCallback? onRemove,
}) async {
  final picker = ref.read(photoPickerProvider);
  final fromCamera = await showModalBottomSheet<bool>(
    context: context,
    builder: (_) => _SourceSheet(onRemove: onRemove),
  );
  if (fromCamera == null) return null;
  return picker.pick(fromCamera: fromCamera, maxSide: maxSide);
}

class _SourceSheet extends StatelessWidget {
  const _SourceSheet({required this.onRemove});

  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo_camera),
            title: Text(l10n.takePhoto),
            onTap: () => Navigator.pop(context, true),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library),
            title: Text(l10n.chooseFromGallery),
            onTap: () => Navigator.pop(context, false),
          ),
          if (onRemove case final onRemove?)
            ListTile(
              iconColor: Theme.of(context).colorScheme.error,
              textColor: Theme.of(context).colorScheme.error,
              leading: const Icon(Icons.delete_outline),
              title: Text(l10n.removePhoto),
              onTap: () {
                Navigator.pop(context);
                onRemove();
              },
            ),
        ],
      ),
    );
  }
}
