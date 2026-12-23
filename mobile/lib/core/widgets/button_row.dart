import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

/// Yonma-yon turgan teng enli tugmalar.
class ButtonRow extends StatelessWidget {
  const ButtonRow({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Row(
    spacing: AppSpacing.small,
    children: [for (final child in children) Expanded(child: child)],
  );
}
