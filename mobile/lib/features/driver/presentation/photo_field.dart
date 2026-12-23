import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/dashed_border.dart';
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
      builder: (field) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.tiny,
        children: [
          _PhotoTile(
            label: label,
            isSelected: field.value != null,
            hasError: field.hasError,
            onTap: () => _pick(context, ref, field),
          ),
          if (field.errorText case final error?)
            Text(
              error,
              style: Theme.of(context).textTheme.bodySmall!
                  .copyWith(color: Theme.of(context).colorScheme.error),
            ),
        ],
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

class _PhotoTile extends StatelessWidget {
  const _PhotoTile({
    required this.label,
    required this.isSelected,
    required this.hasError,
    required this.onTap,
  });

  static const _iconBoxSize = 44.0;

  final String label;
  final bool isSelected;
  final bool hasError;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Material(
      color: colors.card,
      borderRadius: BorderRadius.circular(AppRadius.card),
      clipBehavior: Clip.antiAlias,
      child: CustomPaint(
        foregroundPainter: DashedBorder(
          color: hasError ? colors.error : colors.outline,
          radius: AppRadius.card,
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.all(AppSpacing.medium),
          leading: Container(
            width: _iconBoxSize,
            height: _iconBoxSize,
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(AppRadius.field),
            ),
            child: Icon(
              isSelected ? Icons.check_circle : Icons.add_a_photo_outlined,
              color: colors.onPrimaryContainer,
            ),
          ),
          title: Text(label, style: theme.textTheme.titleMedium),
          subtitle: isSelected
              ? Text(AppLocalizations.of(context).photoSelected)
              : null,
          onTap: onTap,
        ),
      ),
    );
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
