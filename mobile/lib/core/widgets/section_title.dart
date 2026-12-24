import 'package:material_ui/material_ui.dart';

/// Bitta ro'yxat ichidagi bo'lim sarlavhasi.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: Theme.of(context).textTheme.titleMedium);
}
