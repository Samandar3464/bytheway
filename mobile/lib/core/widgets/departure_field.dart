import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'formats.dart';

class DepartureField extends StatelessWidget {
  const DepartureField({
    required this.value,
    required this.onChanged,
    super.key,
  });

  static const _planAhead = Duration(days: 30);

  final DateTime value;
  final ValueChanged<DateTime> onChanged;

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: value.isBefore(now) ? now : value,
      firstDate: now,
      lastDate: now.add(_planAhead),
    );
    if (date == null || !context.mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(value),
    );
    if (time == null) return;
    onChanged(
      DateTime(date.year, date.month, date.day, time.hour, time.minute),
    );
  }

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => _pick(context),
    child: InputDecorator(
      decoration: InputDecoration(
        labelText: AppLocalizations.of(context).departAt,
        prefixIcon: const Icon(Icons.schedule),
      ),
      child: Text(formatTime(value)),
    ),
  );
}
