import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/config.dart';
import '../../../app/theme.dart';
import '../../../core/map/geo_point.dart';
import '../../../core/map/point_field.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/count_field.dart';
import '../../../core/widgets/departure_field.dart';
import '../../../core/widgets/error_text.dart';
import '../../../core/widgets/messages.dart';
import '../../../core/widgets/price_field.dart';
import '../../../core/widgets/template_chips.dart';
import '../../../core/widgets/template_name_dialog.dart';
import '../../../l10n/app_localizations.dart';
import '../../driver/presentation/driver_view_model.dart';
import '../domain/radius_limits.dart';
import '../domain/saved_route.dart';
import '../domain/trip.dart';
import 'trip_view_models.dart';

class TripFormScreen extends ConsumerStatefulWidget {
  const TripFormScreen({this.template, super.key});

  /// Shablondan ochilsa, vaqtdan boshqa hammasi to'ldirilgan bo'ladi.
  final SavedRoute? template;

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

  /// Tanlanmaguncha `null`, unda administrator belgilagan odatdagisi olinadi.
  double? _radiusKm;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    if (widget.template case final template?) _fillFrom(template);
  }

  @override
  void dispose() {
    _price.dispose();
    super.dispose();
  }

  void _fillFrom(SavedRoute route) {
    _start = route.start;
    _end = route.end;
    _radiusKm = route.radiusKm;
    _seats = route.seats;
    _price.text = '${route.pricePerPerson}';
  }

  /// Shablondagi o'rin soni hozirgi mashinadan ko'p bo'lishi mumkin.
  int _seatsIn(int vehicleSeats) => min(_seats, vehicleSeats);

  int get _vehicleSeats => ref.read(driverProvider).value?.vehicle.seats ?? 1;

  double _radiusIn(RadiusLimits limits) =>
      limits.within(_radiusKm ?? limits.defaultKm);

  Future<void> _publish(RadiusLimits limits) => _submit(() async {
    await ref
        .read(tripsProvider.notifier)
        .publish(
          NewTrip(
            start: _start!,
            end: _end!,
            departAt: _departAt,
            seats: _seatsIn(_vehicleSeats),
            radiusKm: _radiusIn(limits),
            pricePerPerson: int.parse(_price.text),
          ),
        );
    if (mounted) Navigator.pop(context);
  });

  Future<void> _saveRoute(RadiusLimits limits) => _submit(() async {
    final name = await showTemplateNameDialog(context);
    if (name == null) return;
    await ref
        .read(savedRoutesProvider.notifier)
        .save(
          NewSavedRoute(
            name: name,
            start: _start!,
            end: _end!,
            radiusKm: _radiusIn(limits),
            seats: _seatsIn(_vehicleSeats),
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
    final radiusLimits = ref.watch(radiusLimitsProvider);
    final limits = radiusLimits.value;
    final canSubmit = !_submitting && limits != null;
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
                TemplateChips<SavedRoute>(
                  // Yuklanmasa, haydovchi formani qo'lda to'ldiraveradi.
                  templates: ref.watch(savedRoutesProvider).value ?? const [],
                  nameOf: (route) => route.name,
                  onSelected: (route) => setState(() => _fillFrom(route)),
                ),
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
                        value: _seatsIn(vehicleSeats),
                        max: vehicleSeats,
                        onChanged: (seats) => setState(() => _seats = seats),
                      ),
                    ),
                  ],
                ),
                if (limits != null)
                  _RadiusField(
                    limits: limits,
                    value: _radiusIn(limits),
                    onChanged: (radius) => setState(() => _radiusKm = radius),
                  )
                else
                  _RadiusPending(
                    error: radiusLimits.error,
                    onRetry: () => ref.invalidate(radiusLimitsProvider),
                  ),
                PriceField(controller: _price),
                FilledButton(
                  onPressed: canSubmit ? () => _publish(limits) : null,
                  child: Text(l10n.publish),
                ),
                TextButton(
                  onPressed: canSubmit ? () => _saveRoute(limits) : null,
                  child: Text(l10n.saveTemplate),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Chegaralar kelguncha radius o'rnida turadi: ularsiz e'lon berib bo'lmaydi.
class _RadiusPending extends StatelessWidget {
  const _RadiusPending({required this.error, required this.onRetry});

  final Object? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppCard(
      children: [
        Text(l10n.radius, style: Theme.of(context).textTheme.labelMedium),
        if (error case final error?) ...[
          Text(errorText(l10n, error)),
          OutlinedButton(onPressed: onRetry, child: Text(l10n.retry)),
        ] else
          const LinearProgressIndicator(),
      ],
    );
  }
}

class _RadiusField extends StatelessWidget {
  const _RadiusField({
    required this.limits,
    required this.value,
    required this.onChanged,
  });

  final RadiusLimits limits;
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
          min: limits.minKm,
          max: limits.maxKm,
          semanticFormatterCallback: l10n.radiusValue,
          onChanged: (km) => onChanged(limits.snap(km)),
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
