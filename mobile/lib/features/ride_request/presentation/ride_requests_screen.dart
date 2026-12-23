import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/formats.dart';
import '../../../core/widgets/messages.dart';
import '../../../core/widgets/refreshable_list.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/ride_request.dart';
import 'ride_request_view_models.dart';

/// Yo'lovchi bo'limi: o'z e'lonlari.
class RideRequestsScreen extends ConsumerWidget {
  const RideRequestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.myRequests)),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null, // bo'limlar birga ochiq turadi, teglar to'qnashadi
        icon: const Icon(Icons.search),
        label: Text(l10n.findDriver),
        onPressed: () => context.push(Routes.newRideRequest),
      ),
      body: AsyncView(
        value: ref.watch(rideRequestsProvider),
        onRetry: () => ref.invalidate(rideRequestsProvider),
        builder: (requests) => RefreshableList(
          emptyText: l10n.noRequests,
          onRefresh: () => ref.refresh(rideRequestsProvider.future),
          children: [
            for (final request in requests) _RequestCard(request: request),
          ],
        ),
      ),
    );
  }
}

class _RequestCard extends ConsumerWidget {
  const _RequestCard({required this.request});

  final RideRequest request;

  Future<void> _cancel(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(rideRequestsProvider.notifier).cancel(request.id);
    } on Exception catch (error) {
      if (context.mounted) showError(context, error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final open = request.status == RideRequestStatus.open;
    final status = switch (request.status) {
      RideRequestStatus.open => l10n.requestOpen,
      RideRequestStatus.matched => l10n.requestMatched,
      RideRequestStatus.expired => l10n.requestExpired,
      RideRequestStatus.cancelled => l10n.cancelled,
    };
    return Card(
      child: ListTile(
        title: Text(
          '${formatTime(request.departAt)} · '
          '${formatPrice(l10n, request.pricePerPerson)}',
        ),
        subtitle: Text('$status · ${l10n.peopleCount(request.partySize)}'),
        onTap: open ? () => context.push(Routes.matches(request.id)) : null,
        trailing: open
            ? TextButton(
                onPressed: () => _cancel(context, ref),
                child: Text(l10n.cancel),
              )
            : null,
      ),
    );
  }
}
