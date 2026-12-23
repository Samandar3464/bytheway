import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/dialog_buttons.dart';
import '../../../core/widgets/labeled_field.dart';
import '../../../l10n/app_localizations.dart';

const _maxScore = 5;
const _maxCommentLength = 500;

typedef RatingAnswer = ({int score, String comment});

Future<RatingAnswer?> askRating(BuildContext context) =>
    showDialog<RatingAnswer>(
      context: context,
      builder: (_) => const _RateDialog(),
    );

class _RateDialog extends StatefulWidget {
  const _RateDialog();

  @override
  State<_RateDialog> createState() => _RateDialogState();
}

class _RateDialogState extends State<_RateDialog> {
  final _comment = TextEditingController();
  int _score = 0;

  static const _starSize = 32.0;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return AlertDialog(
      title: Text(l10n.rateRide, textAlign: TextAlign.center),
      content: DialogContent(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.medium,
            children: [
              FittedBox(
                child: Row(
                  children: [
                    for (var score = 1; score <= _maxScore; score++)
                      IconButton(
                        tooltip: '$score',
                        iconSize: _starSize,
                        color: score <= _score
                            ? colors.star
                            : colors.onSurfaceVariant,
                        icon: Icon(
                          score <= _score ? Icons.star : Icons.star_outline,
                        ),
                        onPressed: () => setState(() => _score = score),
                      ),
                  ],
                ),
              ),
              LabeledField(
                label: l10n.commentOptional,
                child: TextField(
                  controller: _comment,
                  maxLength: _maxCommentLength,
                  maxLines: 3,
                  minLines: 3,
                  decoration: InputDecoration(hintText: l10n.commentHint),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        DialogButtons(
          submitText: l10n.submit,
          onSubmit: _score == 0
              ? null
              : () => Navigator.pop(context, (
                  score: _score,
                  comment: _comment.text.trim(),
                )),
        ),
      ],
    );
  }
}
