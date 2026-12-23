import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

/// "Cobalt, Oq · 01A123BC": davlat raqami harfma-harf o'qiladigan shriftda.
class VehicleText extends StatelessWidget {
  const VehicleText({
    required this.description,
    required this.plate,
    this.style,
    super.key,
  });

  final String description;
  final String plate;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      text: '$description · ',
      children: [
        TextSpan(
          text: plate,
          style: Theme.of(context).textTheme.mono.copyWith(color: style?.color),
        ),
      ],
    ),
    style: style,
  );
}
