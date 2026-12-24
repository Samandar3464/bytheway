import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/map/point_field.dart';
import '../../../core/widgets/icon_line.dart';
import '../../../core/widgets/messages.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/ride_request.dart';
import 'ride_request_view_models.dart';

/// Hali kelishilmagan e'lonning chiqish va tushish joyini o'zgartirish.
class MoveRequestScreen extends ConsumerStatefulWidget {
  const MoveRequestScreen({required this.request, super.key});

  final RideRequest request;

  static Future<void> open(BuildContext context, RideRequest request) =>
      Navigator.of(context, rootNavigator: true).push<void>(
        MaterialPageRoute(builder: (_) => MoveRequestScreen(request: request)),
      );

  @override
  ConsumerState<MoveRequestScreen> createState() => _MoveRequestScreenState();
}

class _MoveRequestScreenState extends ConsumerState<MoveRequestScreen> {
  late var _pickup = widget.request.pickup;
  late var _dropoff = widget.request.dropoff;
  bool _submitting = false;

  Future<void> _save() async {
    setState(() => _submitting = true);
    try {
      await ref
          .read(rideRequestsProvider.notifier)
          .move(widget.request.id, pickup: _pickup, dropoff: _dropoff);
      if (!mounted) return;
      showMessage(context, AppLocalizations.of(context).saved);
      Navigator.pop(context);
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
      appBar: AppBar(title: Text(l10n.changePlace)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.medium),
        children: [
          Column(
            spacing: AppSpacing.medium,
            children: [
              PointField(
                label: l10n.pickupPoint,
                value: _pickup,
                mapCenter: _pickup,
                onChanged: (point) => setState(() => _pickup = point),
              ),
              PointField(
                label: l10n.dropoffPoint,
                value: _dropoff,
                isDestination: true,
                mapCenter: _dropoff,
                onChanged: (point) => setState(() => _dropoff = point),
              ),
              IconLine(
                icon: Icons.info_outline,
                text: l10n.changePlaceClosesOffers,
              ),
              FilledButton(
                onPressed: _submitting ? null : _save,
                child: Text(l10n.save),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
