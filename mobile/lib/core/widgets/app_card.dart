import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

/// Oq fon va ingichka chiziqli karta: soyasiz ham quyoshda ajralib turadi.
class AppCard extends StatelessWidget {
  const AppCard({
    required this.children,
    this.onTap,
    this.highlighted = false,
    this.faded = false,
    super.key,
  });

  static const _fadedOpacity = 0.75;

  final List<Widget> children;
  final VoidCallback? onTap;

  /// Hozir harakat kutayotgan karta.
  final bool highlighted;

  /// Yopilgan e'lon yoki taklif.
  final bool faded;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final card = Material(
      color: colors.card,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: highlighted
            ? BorderSide(color: colors.primary, width: 2)
            : BorderSide(color: colors.outlineVariant),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.medium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.cardGap,
            children: children,
          ),
        ),
      ),
    );
    return faded ? Opacity(opacity: _fadedOpacity, child: card) : card;
  }
}

/// Kartaning yuqori qismi: chapda kim yoki qachon, o'ngda narx.
class CardHeader extends StatelessWidget {
  const CardHeader({
    required this.title,
    required this.price,
    this.leading,
    this.badge,
    this.details = const [],
    super.key,
  });

  final String title;
  final Widget price;
  final Widget? leading;
  final Widget? badge;
  final List<Widget> details;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.small,
      children: [
        ?leading,
        Expanded(
          child: DefaultTextStyle.merge(
            style: theme.textTheme.bodyMedium!.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.tiny,
              children: [
                Wrap(
                  spacing: AppSpacing.small,
                  runSpacing: AppSpacing.tiny,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleLarge!.copyWith(
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    ?badge,
                  ],
                ),
                ...details,
              ],
            ),
          ),
        ),
        price,
      ],
    );
  }
}

/// Kartaning pastidagi amallar, ustida chiziq bilan.
class CardFooter extends StatelessWidget {
  const CardFooter({
    required this.children,
    this.alignment = WrapAlignment.end,
    super.key,
  });

  final List<Widget> children;
  final WrapAlignment alignment;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.small,
    children: [
      const Divider(),
      Wrap(
        alignment: alignment,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.small,
        runSpacing: AppSpacing.small,
        children: children,
      ),
    ],
  );
}
