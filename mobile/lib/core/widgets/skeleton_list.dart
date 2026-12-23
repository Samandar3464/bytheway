import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import 'app_card.dart';

/// Ma'lumot kelguncha turadigan kartalar.
class SkeletonList extends StatelessWidget {
  const SkeletonList({super.key});

  static const _cards = 3;

  @override
  Widget build(BuildContext context) => ListView.separated(
    padding: const EdgeInsets.all(AppSpacing.medium),
    itemCount: _cards,
    separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.cardGap),
    itemBuilder: (_, _) => const AppCard(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [_Bar(width: 112, height: 20), _Bar(width: 96, height: 32)],
        ),
        _Bar(width: 192, height: 16),
        Divider(),
        _Bar(width: 224, height: 16),
      ],
    ),
  );
}

class _Bar extends StatelessWidget {
  const _Bar({required this.width, required this.height});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) => Align(
    widthFactor: 1,
    alignment: Alignment.centerLeft,
    child: Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.badge),
      ),
    ),
  );
}
