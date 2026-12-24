import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/refreshable_list.dart';
import '../../../core/widgets/state_message.dart';
import '../../../core/widgets/template_card.dart';
import '../../../l10n/app_localizations.dart';
import 'ride_request_view_models.dart';

/// Yo'lovchining shablonlari.
class SavedRequestsScreen extends ConsumerWidget {
  const SavedRequestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.templates)),
      body: AsyncView(
        value: ref.watch(savedRequestsProvider),
        onRetry: () => ref.invalidate(savedRequestsProvider),
        builder: (templates) => RefreshableList(
          empty: StateMessage(
            icon: Icons.bookmarks_outlined,
            title: l10n.noTemplates,
            hint: l10n.noTemplatesHint,
          ),
          onRefresh: () => ref.refresh(savedRequestsProvider.future),
          children: [
            for (final template in templates)
              TemplateCard(
                name: template.name,
                from: template.pickup,
                to: template.dropoff,
                details: l10n.peopleCount(template.partySize),
                pricePerPerson: template.pricePerPerson,
                // E'londan keyin orqaga qaytilsa, ro'yxat emas, bosh sahifa ochiladi.
                onPublish: () => context.pushReplacement(
                  Routes.newRideRequest,
                  extra: template,
                ),
                onDelete: () => ref
                    .read(savedRequestsProvider.notifier)
                    .delete(template.id),
              ),
          ],
        ),
      ),
    );
  }
}
