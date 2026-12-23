import 'package:material_ui/material_ui.dart';

/// Tor tugmadagi bitta so'z: katta harf rejimida bo'linmaydi, kichrayadi.
class OneLineText extends StatelessWidget {
  const OneLineText(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) =>
      FittedBox(fit: BoxFit.scaleDown, child: Text(text, maxLines: 1));
}
