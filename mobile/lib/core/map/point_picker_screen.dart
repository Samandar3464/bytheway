import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../l10n/app_localizations.dart';
import '../location/location_source.dart';
import '../widgets/messages.dart';
import 'geo_point.dart';
import 'map_camera.dart';
import 'map_usage.dart';
import 'navigator_link.dart';
import 'open_in_maps_button.dart';
import 'place_name.dart';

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
  /// Xarita surilayotganda har kadrda nom so'ralmasin.
  static const _pauseBeforeNaming = Duration(milliseconds: 400);

  final _camera = MapCamera();
  late GeoPoint _center = widget.initial;
  late GeoPoint _named = widget.initial;
  Timer? _naming;
  bool _isLocating = false;
  bool _isMapTouched = false;

  @override
  void initState() {
    super.initState();
    if (widget.startsAtMyLocation) _startAtMyLocation();
  }

  @override
  void dispose() {
    _naming?.cancel();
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

  void _onCenterChanged(GeoPoint point) {
    _center = point;
    _naming?.cancel();
    _naming = Timer(_pauseBeforeNaming, () => setState(() => _named = _center));
  }

  void _moveTo(GeoPoint point) {
    _onCenterChanged(point);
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
                child: TrackedMap(
                  builder: (map) => map.centerPicker(
                    initial: widget.initial,
                    camera: _camera,
                    onCenterChanged: _onCenterChanged,
                  ),
                ),
              ),
              const IgnorePointer(child: _CenterPin()),
              Positioned(
                top: AppSpacing.small,
                left: AppSpacing.small,
                child: OpenInMapsButton(
                  link: () => yandexMapsViewLink(_center),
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
        ColoredBox(
          color: Theme.of(context).colorScheme.card,
          child: SafeArea(
            minimum: const EdgeInsets.all(AppSpacing.medium),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.small,
              children: [
                _ChosenPlace(point: _named),
                FilledButton(
                  onPressed: () => Navigator.pop(context, _center),
                  child: Text(AppLocalizations.of(context).choosePoint),
                ),
                const MapTermsLink(),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class _ChosenPlace extends StatelessWidget {
  const _ChosenPlace({required this.point});

  final GeoPoint point;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PlaceName(point, style: theme.textTheme.titleMedium),
        // OpenStreetMap litsenziyasi manbani ko'rsatishni so'raydi.
        Text(
          AppLocalizations.of(context).streetNamesSource,
          style: theme.textTheme.labelSmall!.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// Doira tagidagi nuqta aynan xarita markazida, ya'ni tanlanadigan joyda.
class _CenterPin extends StatelessWidget {
  const _CenterPin();

  static const _circleSize = 40.0;
  static const _dotSize = 8.0;
  static const _gap = AppSpacing.tiny;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: _circleSize + _gap),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: _gap,
        children: [
          Container(
            width: _circleSize,
            height: _circleSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.primary,
              border: Border.all(color: colors.card, width: 2),
            ),
            child: Icon(Icons.location_on, color: colors.onPrimary),
          ),
          Container(
            width: _dotSize,
            height: _dotSize,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              // Xarita ikkala mavzuda ham och rangda bo'lishi mumkin.
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }
}

class _MyLocationButton extends StatelessWidget {
  const _MyLocationButton({required this.isLocating, required this.onPressed});

  final bool isLocating;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => FloatingActionButton(
    backgroundColor: Theme.of(context).colorScheme.card,
    foregroundColor: Theme.of(context).colorScheme.primary,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.card),
      side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
    ),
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
