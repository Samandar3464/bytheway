import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../link/external_link.dart';
import '../widgets/button_styles.dart';

/// Yandex bepul shartlari (4.1.3.3) xaritada bu tugmani talab qiladi, MapKit
/// uni o'zi chizmaydi. Ustiga boshqa element qo'yilmaydi.
class OpenInMapsButton extends ConsumerWidget {
  const OpenInMapsButton({required this.link, super.key});

  static const _minimumSize = Size(0, 40);

  /// Bosilgan paytda hisoblanadi: xarita surilgan bo'lishi mumkin.
  final Uri Function() link;

  @override
  Widget build(BuildContext context, WidgetRef ref) => FilledButton.icon(
    style: ButtonStyles.tonal(context).merge(
      FilledButton.styleFrom(
        minimumSize: _minimumSize,
        textStyle: Theme.of(context).textTheme.labelMedium,
      ),
    ),
    icon: const Icon(Icons.open_in_new, size: 18),
    onPressed: () => ref.read(externalLinkProvider)(link()),
    label: Text(AppLocalizations.of(context).openInMaps),
  );
}
