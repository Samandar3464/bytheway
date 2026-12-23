import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';
import '../network/api_client.dart';
import 'map_service.dart';

/// Ekrandagi xarita. Bepul Yandex kuniga cheklangan sondagi foydalanuvchiga
/// ruxsat beradi, shuning uchun har ochilish serverga aytiladi.
class TrackedMap extends ConsumerStatefulWidget {
  const TrackedMap({required this.builder, super.key});

  final Widget Function(MapService map) builder;

  @override
  ConsumerState<TrackedMap> createState() => _TrackedMapState();
}

class _TrackedMapState extends ConsumerState<TrackedMap> {
  @override
  void initState() {
    super.initState();
    // Yetib bormasa ham xarita ishlayveradi, keyingi ochilishda sanaladi.
    ref.read(apiClientProvider).post('/api/v1/map-openings').ignore();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(ref.watch(mapServiceProvider));
}

/// Bepul MapKit shartiga ko'ra havola ilovada ko'rinishi kerak. U xarita
/// tagida turadi: xaritaning ustida Yandex logotipini yopib qo'yardi.
class MapTermsLink extends StatelessWidget {
  const MapTermsLink({super.key});

  static final _terms = Uri.parse('https://yandex.ru/legal/maps_termsofuse/');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: () => launchUrl(_terms),
      child: Text(
        AppLocalizations.of(context).mapTerms,
        textAlign: TextAlign.center,
        style: theme.textTheme.labelSmall!.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          decoration: TextDecoration.underline,
        ),
      ),
    );
  }
}
