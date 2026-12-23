import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/dialog_buttons.dart';
import '../../../core/widgets/labeled_field.dart';
import '../../../core/widgets/messages.dart';
import '../../../l10n/app_localizations.dart';
import '../data/api_feedback_repository.dart';
import '../domain/complaint_reason.dart';

const _maxCommentLength = 1000;

typedef _Complaint = ({ComplaintReason reason, String comment});

/// Sababni so'rab, shikoyatni administratorga yuboradi.
Future<void> complain(
  BuildContext context,
  WidgetRef ref, {
  required String bookingId,
}) async {
  final feedback = ref.read(feedbackRepositoryProvider);
  final complaint = await showDialog<_Complaint>(
    context: context,
    builder: (_) => const _ComplaintDialog(),
  );
  if (complaint == null) return;
  try {
    await feedback.complain(
      bookingId,
      reason: complaint.reason,
      comment: complaint.comment,
    );
    if (!context.mounted) return;
    showMessage(context, AppLocalizations.of(context).complaintSent);
  } on Exception catch (error) {
    if (context.mounted) showError(context, error);
  }
}

class _ComplaintDialog extends StatefulWidget {
  const _ComplaintDialog();

  @override
  State<_ComplaintDialog> createState() => _ComplaintDialogState();
}

class _ComplaintDialogState extends State<_ComplaintDialog> {
  final _form = GlobalKey<FormState>();
  final _comment = TextEditingController();
  ComplaintReason? _reason;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop(context, (reason: _reason!, comment: _comment.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.complain),
      content: DialogContent(
        child: Form(
          key: _form,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: AppSpacing.medium,
              children: [
                LabeledField(
                  label: l10n.complaintReason,
                  child: DropdownButtonFormField<ComplaintReason>(
                    isExpanded: true,
                    icon: const Icon(Icons.expand_more),
                    items: [
                      for (final reason in ComplaintReason.values)
                        DropdownMenuItem(
                          value: reason,
                          child: Text(_reasonText(l10n, reason)),
                        ),
                    ],
                    onChanged: (reason) => _reason = reason,
                    validator: (reason) =>
                        reason == null ? l10n.fieldRequired : null,
                  ),
                ),
                LabeledField(
                  label: l10n.whatHappened,
                  child: TextFormField(
                    controller: _comment,
                    maxLength: _maxCommentLength,
                    minLines: 3,
                    maxLines: 4,
                    decoration: InputDecoration(hintText: l10n.detailsHint),
                    validator: (text) =>
                        _reason == ComplaintReason.other && text!.trim().isEmpty
                        ? l10n.fieldRequired
                        : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [DialogButtons(submitText: l10n.submit, onSubmit: _submit)],
    );
  }
}

String _reasonText(AppLocalizations l10n, ComplaintReason reason) =>
    switch (reason) {
      ComplaintReason.noShow => l10n.reasonNoShow,
      ComplaintReason.unsafeDriving => l10n.reasonUnsafeDriving,
      ComplaintReason.rudeBehavior => l10n.reasonRudeBehavior,
      ComplaintReason.priceChanged => l10n.reasonPriceChanged,
      ComplaintReason.other => l10n.reasonOther,
    };
