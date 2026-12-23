import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

/// Pastga tortib yangilanadigan ro'yxat, bo'sh holati bilan.
class RefreshableList extends StatelessWidget {
  const RefreshableList({
    required this.emptyText,
    required this.onRefresh,
    required this.children,
    super.key,
  });

  /// Suzuvchi tugma oxirgi qatorni yopib qo'ymasligi uchun joy.
  static const _bottomSpace = 88.0;

  final String emptyText;
  final RefreshCallback onRefresh;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: onRefresh,
    child: ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.medium,
        AppSpacing.medium,
        AppSpacing.medium,
        _bottomSpace,
      ),
      children: children.isEmpty
          ? [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.large),
                child: Text(emptyText, textAlign: TextAlign.center),
              ),
            ]
          : children,
    ),
  );
}
