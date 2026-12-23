import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

/// Pastga tortib yangilanadigan ro'yxat, bo'sh holati bilan.
class RefreshableList extends StatelessWidget {
  const RefreshableList({
    required this.empty,
    required this.onRefresh,
    required this.children,
    super.key,
  });

  /// Suzuvchi tugma oxirgi qatorni yopib qo'ymasligi uchun joy.
  static const _bottomSpace = 88.0;

  final Widget empty;
  final RefreshCallback onRefresh;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: onRefresh,
    child: children.isEmpty
        ? CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [SliverFillRemaining(hasScrollBody: false, child: empty)],
          )
        : ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.medium,
              AppSpacing.medium,
              AppSpacing.medium,
              _bottomSpace,
            ),
            itemCount: children.length,
            separatorBuilder: (_, _) =>
                const SizedBox(height: AppSpacing.cardGap),
            itemBuilder: (_, index) => children[index],
          ),
  );
}
