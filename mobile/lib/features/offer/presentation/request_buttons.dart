import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/button_row.dart';
import '../../../core/widgets/one_line_text.dart';
import '../../../l10n/app_localizations.dart';

/// Mos haydovchi yoki yo'lovchi kartasining ikki amali.
class RequestButtons extends StatelessWidget {
  const RequestButtons({
    required this.onShowMap,
    required this.onSend,
    super.key,
  });

  /// Ruscha yozuv ham yonma-yon ikki tugmaga sig'sin.
  static const _padding = EdgeInsets.symmetric(horizontal: AppSpacing.small);

  final VoidCallback onShowMap;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ButtonRow(
      children: [
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 52),
            padding: _padding,
          ),
          icon: const Icon(Icons.map_outlined),
          label: OneLineText(l10n.showOnMap),
          onPressed: onShowMap,
        ),
        FilledButton(
          style: FilledButton.styleFrom(padding: _padding),
          onPressed: onSend,
          child: OneLineText(l10n.sendRequest),
        ),
      ],
    );
  }
}
