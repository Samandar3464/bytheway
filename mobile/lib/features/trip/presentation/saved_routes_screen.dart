import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/refreshable_list.dart';
import '../../../core/widgets/state_message.dart';
import '../../../core/widgets/template_card.dart';
import '../../../l10n/app_localizations.dart';
import 'trip_view_models.dart';

/// Haydovchining shablonlari.
class SavedRoutesScreen extends ConsumerWidget {
  const SavedRoutesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.templates)),
      body: AsyncView(
        value: ref.watch(savedRoutesProvider),
        onRetry: () => ref.invalidate(savedRoutesProvider),
        builder: (templates) => RefreshableList(
          empty: StateMessage(
            icon: Icons.bookmarks_outlined,
            title: l10n.noTemplates,
            hint: l10n.noTemplatesHint,
          ),
          onRefresh: () => ref.refresh(savedRoutesProvider.future),
          children: [
            for (final template in templates)
              TemplateCard(
                name: template.name,
                from: template.start,
                to: template.end,
                details:
                    '${l10n.seatsCount(template.seats)} · '
                    '${l10n.radiusValue(template.radiusKm)}',
                pricePerPerson: template.pricePerPerson,
                // E'londan keyin orqaga qaytilsa, ro'yxat emas, bosh sahifa ochiladi.
                onPublish: () =>
                    context.pushReplacement(Routes.newTrip, extra: template),
                onDelete: () =>
                    ref.read(savedRoutesProvider.notifier).delete(template.id),
              ),
          ],
        ),
      ),
    );
  }
}
