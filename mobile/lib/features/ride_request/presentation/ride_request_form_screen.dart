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
import '../../../core/widgets/template_chips.dart';
import '../../../core/widgets/template_name_dialog.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/ride_request.dart';
import '../domain/saved_request.dart';
import 'ride_request_view_models.dart';

class RideRequestFormScreen extends ConsumerStatefulWidget {
  const RideRequestFormScreen({this.template, super.key});

  /// Shablondan ochilsa, vaqtdan boshqa hammasi to'ldirilgan bo'ladi.
  final SavedRequest? template;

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
  void initState() {
    super.initState();
    if (widget.template case final template?) _fillFrom(template);
  }

  @override
  void dispose() {
    _price.dispose();
    super.dispose();
  }

  void _fillFrom(SavedRequest template) {
    _pickup = template.pickup;
    _dropoff = template.dropoff;
    _people = template.partySize;
    _price.text = '${template.pricePerPerson}';
  }

  Future<void> _open() => _submit(() async {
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
  });

  Future<void> _saveTemplate() => _submit(() async {
    final name = await showTemplateNameDialog(context);
    if (name == null) return;
    await ref
        .read(savedRequestsProvider.notifier)
        .save(
          NewSavedRequest(
            name: name,
            pickup: _pickup!,
            dropoff: _dropoff!,
            partySize: _people,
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
                TemplateChips<SavedRequest>(
                  // Yuklanmasa, yo'lovchi formani qo'lda to'ldiraveradi.
                  templates: ref.watch(savedRequestsProvider).value ?? const [],
                  nameOf: (template) => template.name,
                  onSelected: (template) => setState(() => _fillFrom(template)),
                ),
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
                  onChanged: (people) => setState(() => _people = people),
                ),
                PriceField(controller: _price),
                FilledButton(
                  onPressed: _submitting ? null : _open,
                  child: Text(l10n.search),
                ),
                TextButton(
                  onPressed: _submitting ? null : _saveTemplate,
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
