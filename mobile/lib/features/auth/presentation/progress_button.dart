import 'package:material_ui/material_ui.dart';

class ProgressButton extends StatelessWidget {
  const ProgressButton({
    required this.text,
    required this.isLoading,
    required this.onPressed,
    super.key,
  });

  final String text;
  final bool isLoading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: isLoading ? null : onPressed,
    child: isLoading
        ? const SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Text(text),
  );
}
