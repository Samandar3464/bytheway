import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../map/geo_point.dart';
import '../map/place_line.dart';
import 'app_card.dart';
import 'button_styles.dart';
import 'dialog_buttons.dart';
import 'messages.dart';
import 'price_tag.dart';

/// Saqlangan yo'nalish: undan yangi e'lon beriladi yoki u o'chiriladi.
class TemplateCard extends StatelessWidget {
  const TemplateCard({
    required this.name,
    required this.from,
    required this.to,
    required this.details,
    required this.pricePerPerson,
    required this.onPublish,
    required this.onDelete,
    super.key,
  });

  final String name;
  final GeoPoint from;
  final GeoPoint to;
  final String details;
  final int pricePerPerson;
  final VoidCallback onPublish;
  final Future<void> Function() onDelete;

  Future<void> _delete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => _DeleteDialog(name: name),
    );
    if (confirmed != true) return;
    try {
      await onDelete();
    } on Exception catch (error) {
      if (context.mounted) showError(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppCard(
      children: [
        CardHeader(
          title: name,
          price: PriceTag(pricePerPerson),
          details: [Text(details)],
        ),
        PlaceLine(from),
        PlaceLine(to, isDestination: true),
        CardFooter(
          children: [
            OutlinedButton(
              style: ButtonStyles.danger(context),
              onPressed: () => _delete(context),
              child: Text(l10n.delete),
            ),
            FilledButton(
              style: ButtonStyles.compact(context),
              onPressed: onPublish,
              child: Text(l10n.publishAgain),
            ),
          ],
        ),
      ],
    );
  }
}

class _DeleteDialog extends StatelessWidget {
  const _DeleteDialog({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.deleteTemplate),
      content: DialogContent(child: Text(name)),
      actions: [
        DialogButtons(
          submitText: l10n.delete,
          isDestructive: true,
          onSubmit: () => Navigator.pop(context, true),
        ),
      ],
    );
  }
}
