import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// E'lonlar ro'yxati ustidagi "Shablonlar" tugmasi.
class TemplatesButton extends StatelessWidget {
  const TemplatesButton({required this.onPressed, super.key});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => TextButton.icon(
    icon: const Icon(Icons.bookmarks_outlined),
    label: Text(AppLocalizations.of(context).templates),
    onPressed: onPressed,
  );
}
