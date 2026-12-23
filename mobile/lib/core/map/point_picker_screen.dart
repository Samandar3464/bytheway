import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../l10n/app_localizations.dart';
import 'geo_point.dart';
import 'map_service.dart';

/// Xarita suriladi, o'rtadagi belgi tanlanadigan joyni ko'rsatadi.
class PointPickerScreen extends ConsumerStatefulWidget {
  const PointPickerScreen({
    required this.title,
    required this.initial,
    super.key,
  });

  final String title;
  final GeoPoint initial;

  static Future<GeoPoint?> open(
    BuildContext context, {
    required String title,
    required GeoPoint initial,
  }) => Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute(
      builder: (_) => PointPickerScreen(title: title, initial: initial),
    ),
  );

  @override
  ConsumerState<PointPickerScreen> createState() => _PointPickerScreenState();
}

class _PointPickerScreenState extends ConsumerState<PointPickerScreen> {
  static const _pinSize = 48.0;

  late GeoPoint _center = widget.initial;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.title)),
    body: Column(
      children: [
        Expanded(
          child: Stack(
            alignment: Alignment.center,
            children: [
              ref
                  .watch(mapServiceProvider)
                  .centerPicker(
                    initial: widget.initial,
                    onCenterChanged: (point) => _center = point,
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
