import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../app/theme.dart';
import '../../../core/map/place_line.dart';
import '../../../core/map/ride_points_screen.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/button_row.dart';
import '../../../core/widgets/button_styles.dart';
import '../../../core/widgets/confirm_cancel.dart';
import '../../../core/widgets/formats.dart';
import '../../../core/widgets/icon_line.dart';
import '../../../core/widgets/messages.dart';
import '../../../core/widgets/one_line_text.dart';
import '../../../core/widgets/price_tag.dart';
import '../../../core/widgets/refreshable_list.dart';
import '../../../core/widgets/state_message.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../core/widgets/templates_button.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/ride_request.dart';
import 'extension_sheet.dart';
import 'move_request_screen.dart';
import 'ride_request_view_models.dart';

/// Yo'lovchi bo'limi: o'z e'lonlari.
class RideRequestsScreen extends ConsumerWidget {
  const RideRequestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final requests = ref.watch(rideRequestsProvider);
    void findDriver() => context.push(Routes.newRideRequest);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.myRequests,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        actions: [
          TemplatesButton(onPressed: () => context.push(Routes.savedRequests)),
        ],
      ),
      // Bo'sh ro'yxatda shu tugma ekran o'rtasida turadi.
      floatingActionButton: requests.value?.isEmpty ?? false
          ? null
          : FloatingActionButton.extended(
              heroTag: null, // bo'limlar birga ochiq turadi, teglar to'qnashadi
              icon: const Icon(Icons.search),
              label: Text(l10n.findDriver),
              onPressed: findDriver,
            ),
      body: AsyncView(
        value: requests,
        onRetry: () => ref.invalidate(rideRequestsProvider),
        builder: (requests) => RefreshableList(
          empty: StateMessage(
            icon: Icons.alt_route,
            title: l10n.noRequests,
            hint: l10n.noRequestsHint,
            action: FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
              icon: const Icon(Icons.search),
              label: Text(l10n.findDriver),
              onPressed: findDriver,
            ),
          ),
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

  /// Ruscha yozuv ham yonma-yon ikki tugmaga sig'sin.
  static final _narrowPadding = OutlinedButton.styleFrom(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.small),
  );

  final RideRequest request;

  Future<void> _cancel(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await confirmCancel(
      context,
      question: l10n.cancelRequestQuestion,
      hint: l10n.cancelRequestHint,
    );
    if (!confirmed || !context.mounted) return;
    try {
      await ref.read(rideRequestsProvider.notifier).cancel(request.id);
    } on Exception catch (error) {
      if (context.mounted) showError(context, error);
    }
  }

  Future<void> _extend(BuildContext context, WidgetRef ref) async {
    final extra = await askExtension(context);
    if (extra == null || !context.mounted) return;
    try {
      await ref.read(rideRequestsProvider.notifier).extend(request.id, extra);
    } on Exception catch (error) {
      if (context.mounted) showError(context, error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final open = request.status == RideRequestStatus.open;
    final (status, tone) = switch (request.status) {
      RideRequestStatus.open => (l10n.requestOpen, StatusTone.waiting),
      RideRequestStatus.matched => (l10n.requestMatched, StatusTone.success),
      RideRequestStatus.expired => (l10n.requestExpired, StatusTone.neutral),
      RideRequestStatus.cancelled => (l10n.cancelled, StatusTone.error),
    };
    final hidden = request.status == RideRequestStatus.expired;
    final closed = !open && request.status != RideRequestStatus.matched;
    return AppCard(
      onTap: closed ? null : () => context.push(Routes.rideRequest(request.id)),
      faded: closed && !hidden,
      children: [
        CardHeader(
          title: formatTime(request.departAt),
          price: PriceTag(request.pricePerPerson, active: open),
          details: [
            Wrap(
              spacing: AppSpacing.small,
              runSpacing: AppSpacing.tiny,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                StatusBadge(status, tone: tone),
                Text(l10n.peopleCount(request.partySize)),
              ],
            ),
          ],
        ),
        PlaceLine(request.pickup),
        PlaceLine(request.dropoff, isDestination: true),
        if (open || hidden)
          IconLine(
            icon: hidden ? Icons.visibility_off_outlined : Icons.schedule,
            text: hidden
                ? l10n.requestHidden
                : l10n.requestVisibleUntil(formatTime(request.expiresAt)),
          ),
        if (!closed)
          ButtonRow(
            children: [
              OutlinedButton(
                style: _narrowPadding,
                onPressed: () => RidePointsScreen.open(
                  context,
                  title: l10n.myRequest,
                  pickup: request.pickup,
                  dropoff: request.dropoff,
                  isMine: true,
                ),
                child: OneLineText(l10n.showOnMap),
              ),
              if (open)
                OutlinedButton(
                  style: _narrowPadding,
                  onPressed: () => MoveRequestScreen.open(context, request),
                  child: OneLineText(l10n.changePlace),
                ),
            ],
          ),
        if (open || hidden)
          CardFooter(
            children: [
              ButtonRow(
                children: [
                  OutlinedButton(
                    style: ButtonStyles.danger(context).merge(_narrowPadding),
                    onPressed: () => _cancel(context, ref),
                    child: OneLineText(l10n.cancel),
                  ),
                  OutlinedButton(
                    style: _narrowPadding,
                    onPressed: () => _extend(context, ref),
                    child: OneLineText(l10n.extend),
                  ),
                ],
              ),
            ],
          ),
      ],
    );
  }
}
