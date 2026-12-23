import 'package:material_ui/material_ui.dart';

import 'labeled_field.dart';

class CountField extends StatelessWidget {
  const CountField({
    required this.label,
    required this.value,
    required this.max,
    required this.onChanged,
    super.key,
  });

  final String label;
  final int value;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => LabeledField(
    label: label,
    child: DropdownButtonFormField(
      initialValue: value,
      icon: const Icon(Icons.expand_more),
      items: [
        for (var count = 1; count <= max; count++)
          DropdownMenuItem(value: count, child: Text('$count')),
      ],
      onChanged: (count) => onChanged(count!),
    ),
  );
}
