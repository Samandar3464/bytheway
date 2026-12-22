import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/messages.dart';
import '../../../l10n/app_localizations.dart';
import 'photo_picker.dart';

class PhotoField extends ConsumerWidget {
  const PhotoField({required this.label, required this.onSaved, super.key});

  final String label;
  final FormFieldSetter<String> onSaved;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return FormField<String>(
      onSaved: onSaved,
      validator: (path) => path == null ? l10n.photoRequired : null,
      builder: (field) => InputDecorator(
        decoration: InputDecoration(errorText: field.errorText),
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(
            field.value == null ? Icons.add_a_photo : Icons.check_circle,
          ),
          title: Text(label),
          subtitle: field.value == null ? null : Text(l10n.photoSelected),
          onTap: () => _pick(context, ref, field),
        ),
      ),
    );
  }

  Future<void> _pick(
    BuildContext context,
    WidgetRef ref,
    FormFieldState<String> field,
  ) async {
    final fromCamera = await showModalBottomSheet<bool>(
      context: context,
      builder: (_) => const _SourceSheet(),
    );
    if (fromCamera == null) return;
    try {
      final path = await ref
          .read(photoPickerProvider)
          .pick(fromCamera: fromCamera);
      if (path != null && field.mounted) field.didChange(path);
    } on Exception catch (error) {
      if (context.mounted) showError(context, error);
    }
  }
}

class _SourceSheet extends StatelessWidget {
  const _SourceSheet();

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
        ],
      ),
    );
  }
}
