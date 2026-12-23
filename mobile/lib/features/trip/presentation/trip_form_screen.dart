import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/config.dart';
import '../../../app/theme.dart';
import '../../../core/map/geo_point.dart';
import '../../../core/map/point_field.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/count_field.dart';
import '../../../core/widgets/departure_field.dart';
import '../../../core/widgets/messages.dart';
import '../../../core/widgets/price_field.dart';
import '../../../l10n/app_localizations.dart';
import '../../driver/presentation/driver_view_model.dart';
import '../domain/saved_route.dart';
import '../domain/trip.dart';
import 'route_name_dialog.dart';
import 'trip_view_models.dart';

class TripFormScreen extends ConsumerStatefulWidget {
  const TripFormScreen({super.key});

  @override
  ConsumerState<TripFormScreen> createState() => _TripFormScreenState();
}

class _TripFormScreenState extends ConsumerState<TripFormScreen> {
  static const _timeToGetReady = Duration(minutes: 15);

  final _form = GlobalKey<FormState>();
  final _price = TextEditingController();
  GeoPoint? _start;
  GeoPoint? _end;
  DateTime _departAt = DateTime.now().add(_timeToGetReady);
  int _seats = 1;
  double _radiusKm = _RadiusField.initial;
  bool _submitting = false;

  @override
  void dispose() {
    _price.dispose();
    super.dispose();
  }

  void _fillFrom(SavedRoute route) => setState(() {
    _start = route.start;
    _end = route.end;
    _radiusKm = route.radiusKm;
    _price.text = '${route.pricePerPerson}';
  });

  Future<void> _publish() => _submit(() async {
    await ref
        .read(tripsProvider.notifier)
        .publish(
          NewTrip(
            start: _start!,
            end: _end!,
            departAt: _departAt,
            seats: _seats,
            radiusKm: _radiusKm,
            pricePerPerson: int.parse(_price.text),
          ),
        );
    if (mounted) Navigator.pop(context);
  });

  Future<void> _saveRoute() => _submit(() async {
    final name = await showRouteNameDialog(context);
    if (name == null) return;
    await ref
        .read(savedRoutesProvider.notifier)
        .save(
          SavedRoute(
            name: name,
            start: _start!,
            end: _end!,
            radiusKm: _radiusKm,
            pricePerPerson: int.parse(_price.text),
          ),
        );
    if (mounted) showMessage(context, AppLocalizations.of(context).saved);
  });

  Future<void> _submit(Future<void> Function() action) async {
    if (!_form.currentState!.validate()) return;
    setState(() => _submitting = true);
    try {
      await action();
    } on Exception catch (error) {
      if (mounted) showError(context, error);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final vehicleSeats = ref.watch(driverProvider).value?.vehicle.seats ?? 1;
    // Ro'yxat formani ochiq tutish uchun kuzatiladi, xatosi formaga xalal bermaydi.
    ref.watch(tripsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.publishTrip)),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.medium),
          children: [
            Column(
              spacing: AppSpacing.medium,
              children: [
                _SavedRoutes(onSelected: _fillFrom),
                PointField(
                  label: l10n.startPoint,
                  value: _start,
                  mapCenter: _end ?? AppConfig.defaultMapCenter,
                  startsAtMyLocation: true,
                  onChanged: (point) => setState(() => _start = point),
                ),
                PointField(
                  label: l10n.endPoint,
                  value: _end,
                  isDestination: true,
                  mapCenter: _start ?? AppConfig.defaultMapCenter,
                  onChanged: (point) => setState(() => _end = point),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  spacing: AppSpacing.small,
                  children: [
                    Expanded(
                      child: DepartureField(
                        value: _departAt,
                        onChanged: (time) => setState(() => _departAt = time),
                      ),
                    ),
                    Expanded(
                      child: CountField(
                        label: l10n.freeSeats,
                        value: _seats,
                        max: vehicleSeats,
                        onChanged: (seats) => _seats = seats,
                      ),
                    ),
                  ],
                ),
                _RadiusField(
                  value: _radiusKm,
                  onChanged: (radius) => setState(() => _radiusKm = radius),
                ),
                PriceField(controller: _price),
                FilledButton(
                  onPressed: _submitting ? null : _publish,
                  child: Text(l10n.publish),
                ),
                TextButton(
                  onPressed: _submitting ? null : _saveRoute,
                  child: Text(l10n.saveRoute),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SavedRoutes extends ConsumerWidget {
  const _SavedRoutes({required this.onSelected});

  final ValueChanged<SavedRoute> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Yuklanmasa, haydovchi formani qo'lda to'ldiraveradi.
    final routes = ref.watch(savedRoutesProvider).value ?? const [];
    if (routes.isEmpty) return const SizedBox.shrink();
    return Align(
      alignment: Alignment.centerLeft,
      child: Wrap(
        spacing: AppSpacing.small,
        children: [
          for (final route in routes)
            ActionChip(
              avatar: const Icon(Icons.bookmark_outline),
              label: Text(route.name),
              onPressed: () => onSelected(route),
            ),
        ],
      ),
    );
  }
}

/// Chegaralar serverdagi `app.trip` sozlamasi bilan bir xil, u yerda ham
/// tekshiriladi.
class _RadiusField extends StatelessWidget {
  const _RadiusField({required this.value, required this.onChanged});

  static const initial = 1.0;
  static const _min = 0.5;
  static const _max = 10.0;
  static const _step = 0.5;

  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return AppCard(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(l10n.radius, style: theme.textTheme.labelMedium),
            Text(
              l10n.kilometers(value),
              style: theme.textTheme.titleMedium!.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        ),
        Slider(
          value: value,
          min: _min,
          max: _max,
          divisions: (_max - _min) ~/ _step,
          label: l10n.radiusValue(value),
          onChanged: onChanged,
        ),
        Text(
          l10n.radiusHint,
          style: theme.textTheme.bodyMedium!.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
