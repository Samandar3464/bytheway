import 'package:material_ui/material_ui.dart';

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

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.rateRide),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FittedBox(
              child: Row(
                children: [
                  for (var score = 1; score <= _maxScore; score++)
                    IconButton(
                      tooltip: '$score',
                      icon: Icon(
                        score <= _score ? Icons.star : Icons.star_outline,
                      ),
                      onPressed: () => setState(() => _score = score),
                    ),
                ],
              ),
            ),
            TextField(
              controller: _comment,
              maxLength: _maxCommentLength,
              maxLines: 3,
              minLines: 1,
              decoration: InputDecoration(labelText: l10n.commentOptional),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.back),
        ),
        FilledButton(
          onPressed: _score == 0
              ? null
              : () => Navigator.pop(context, (
                  score: _score,
                  comment: _comment.text.trim(),
                )),
          child: Text(l10n.submit),
        ),
      ],
    );
  }
}
