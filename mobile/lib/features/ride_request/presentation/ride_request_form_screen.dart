import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/config.dart';
import '../../../app/router.dart';
import '../../../app/theme.dart';
import '../../../core/map/geo_point.dart';
import '../../../core/map/point_field.dart';
import '../../../core/widgets/count_field.dart';
import '../../../core/widgets/departure_field.dart';
import '../../../core/widgets/messages.dart';
import '../../../core/widgets/price_field.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/ride_request.dart';
import 'ride_request_view_models.dart';

class RideRequestFormScreen extends ConsumerStatefulWidget {
  const RideRequestFormScreen({super.key});

  @override
  ConsumerState<RideRequestFormScreen> createState() =>
      _RideRequestFormScreenState();
}

class _RideRequestFormScreenState extends ConsumerState<RideRequestFormScreen> {
  static const _maxPeople = 8;
  static const _timeToGetReady = Duration(minutes: 15);

  final _form = GlobalKey<FormState>();
  final _price = TextEditingController();
  GeoPoint? _pickup;
  GeoPoint? _dropoff;
  DateTime _departAt = DateTime.now().add(_timeToGetReady);
  int _people = 1;
  bool _submitting = false;

  @override
  void dispose() {
    _price.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _submitting = true);
    try {
      final request = await ref
          .read(rideRequestsProvider.notifier)
          .open(
            NewRideRequest(
              pickup: _pickup!,
              dropoff: _dropoff!,
              departAt: _departAt,
              partySize: _people,
              pricePerPerson: int.parse(_price.text),
            ),
          );
      if (mounted) context.pushReplacement(Routes.rideRequest(request.id));
    } on Exception catch (error) {
      if (mounted) showError(context, error);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.findDriver)),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.medium),
          children: [
            Column(
              spacing: AppSpacing.medium,
              children: [
                PointField(
                  label: l10n.pickupPoint,
                  value: _pickup,
                  mapCenter: _dropoff ?? AppConfig.defaultMapCenter,
                  startsAtMyLocation: true,
                  onChanged: (point) => setState(() => _pickup = point),
                ),
                PointField(
                  label: l10n.dropoffPoint,
                  value: _dropoff,
                  isDestination: true,
                  mapCenter: _pickup ?? AppConfig.defaultMapCenter,
                  onChanged: (point) => setState(() => _dropoff = point),
                ),
                DepartureField(
                  value: _departAt,
                  onChanged: (time) => setState(() => _departAt = time),
                ),
                CountField(
                  label: l10n.people,
                  value: _people,
                  max: _maxPeople,
                  onChanged: (people) => _people = people,
                ),
                PriceField(controller: _price),
                FilledButton(
                  onPressed: _submitting ? null : _open,
                  child: Text(l10n.search),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
