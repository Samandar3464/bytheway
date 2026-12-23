import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../l10n/app_localizations.dart';
import '../link/external_link.dart';
import '../location/location_source.dart';
import '../widgets/messages.dart';
import 'geo_point.dart';
import 'map_camera.dart';
import 'map_service.dart';
import 'navigator_link.dart';

/// Xarita suriladi, o'rtadagi belgi tanlanadigan joyni ko'rsatadi.
class PointPickerScreen extends ConsumerStatefulWidget {
  const PointPickerScreen({
    required this.title,
    required this.initial,
    required this.startsAtMyLocation,
    super.key,
  });

  final String title;
  final GeoPoint initial;
  final bool startsAtMyLocation;

  static Future<GeoPoint?> open(
    BuildContext context, {
    required String title,
    required GeoPoint initial,
    bool startsAtMyLocation = false,
  }) => Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute(
      builder: (_) => PointPickerScreen(
        title: title,
        initial: initial,
        startsAtMyLocation: startsAtMyLocation,
      ),
    ),
  );

  @override
  ConsumerState<PointPickerScreen> createState() => _PointPickerScreenState();
}

class _PointPickerScreenState extends ConsumerState<PointPickerScreen> {
  static const _pinSize = 48.0;
  static const _mapButtonSize = Size(0, 40);

  final _camera = MapCamera();
  late GeoPoint _center = widget.initial;
  bool _isLocating = false;
  bool _isMapTouched = false;

  @override
  void initState() {
    super.initState();
    if (widget.startsAtMyLocation) _startAtMyLocation();
  }

  @override
  void dispose() {
    _camera.dispose();
    super.dispose();
  }

  /// Ruxsat so'ralmaydi va xato ko'rsatilmaydi: buni odam hali so'ragani yo'q.
  /// Xaritani o'zi sura boshlagan bo'lsa, qo'lidan tortib olinmaydi.
  Future<void> _startAtMyLocation() async {
    final location = ref.read(locationSourceProvider);
    if (!await location.isAllowed()) return;
    final point = await location.current();
    if (point != null && mounted && !_isMapTouched) _moveTo(point);
  }

  Future<void> _findMe() async {
    setState(() => _isLocating = true);
    final location = ref.read(locationSourceProvider);
    final isAllowed = await location.ensureAllowed();
    final point = isAllowed ? await location.current() : null;
    if (!mounted) return;
    setState(() => _isLocating = false);
    if (point != null) return _moveTo(point);
    final l10n = AppLocalizations.of(context);
    showMessage(
      context,
      isAllowed ? l10n.myLocationNotFound : l10n.myLocationNotAllowed,
    );
  }

  void _moveTo(GeoPoint point) {
    _center = point;
    _camera.moveTo(point);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.title)),
    body: Column(
      children: [
        Expanded(
          child: Stack(
            alignment: Alignment.center,
            children: [
              Listener(
                onPointerDown: (_) => _isMapTouched = true,
                child: ref
                    .watch(mapServiceProvider)
                    .centerPicker(
                      initial: widget.initial,
                      camera: _camera,
                      onCenterChanged: (point) => _center = point,
                    ),
              ),
              // Belgining uchi, ya'ni pastki qirrasi xarita markaziga tushadi.
              IgnorePointer(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: _pinSize),
                  child: Icon(
                    Icons.location_on,
                    size: _pinSize,
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ),
              // Yandex bepul shartlari (4.1.3.3) bu tugmani talab qiladi, MapKit
              // uni o'zi chizmaydi. Ustiga boshqa element qo'yilmaydi.
              Positioned(
                top: AppSpacing.small,
                left: AppSpacing.small,
                child: FilledButton.tonal(
                  style: FilledButton.styleFrom(minimumSize: _mapButtonSize),
                  onPressed: () => ref.read(externalLinkProvider)(
                    yandexMapsViewLink(_center),
                  ),
                  child: Text(AppLocalizations.of(context).openInMaps),
                ),
              ),
              // Yon tomonda: pastki burchaklarda Yandex logotipi turadi.
              Positioned(
                right: AppSpacing.medium,
                child: _MyLocationButton(
                  isLocating: _isLocating,
                  onPressed: _findMe,
                ),
              ),
            ],
          ),
        ),
        // Tugma xaritadan tashqarida: Yandex logotipi yopilmasligi shart.
        SafeArea(
          minimum: const EdgeInsets.all(AppSpacing.medium),
          child: FilledButton(
            onPressed: () => Navigator.pop(context, _center),
            child: Text(AppLocalizations.of(context).choosePoint),
          ),
        ),
      ],
    ),
  );
}

class _MyLocationButton extends StatelessWidget {
  const _MyLocationButton({required this.isLocating, required this.onPressed});

  final bool isLocating;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => FloatingActionButton(
    tooltip: AppLocalizations.of(context).myLocation,
    onPressed: isLocating ? null : onPressed,
    child: isLocating
        ? const SizedBox.square(
            dimension: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : const Icon(Icons.my_location),
  );
}
