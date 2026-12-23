import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

/// Nomi ustida turadigan maydon. Ekran o'quvchi nom va maydonni birga aytadi.
class LabeledField extends StatelessWidget {
  const LabeledField({required this.label, required this.child, super.key});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.tiny,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelMedium),
        child,
      ],
    ),
  );
}
