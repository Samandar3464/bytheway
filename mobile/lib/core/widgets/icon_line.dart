import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

/// Belgi va uning yonidagi izoh.
class IconLine extends StatelessWidget {
  const IconLine({
    required this.icon,
    required this.text,
    this.style,
    this.iconColor,
    this.trailing,
    super.key,
  });

  final IconData icon;
  final String text;
  final TextStyle? style;
  final Color? iconColor;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(
    spacing: AppSpacing.small,
    children: [
      Icon(
        icon,
        size: 18,
        color: iconColor ?? Theme.of(context).colorScheme.primary,
      ),
      Expanded(child: Text(text, style: style)),
      ?trailing,
    ],
  );
}
