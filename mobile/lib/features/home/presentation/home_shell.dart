import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';

/// Bitta hisobda ikki rol: yo'lovchi va haydovchi bo'limlari shu yerda almashadi.
class HomeShell extends StatelessWidget {
  const HomeShell({required this.shell, super.key});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: shell.goBranch,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.hail),
            label: l10n.passenger,
          ),
          NavigationDestination(
            icon: const Icon(Icons.directions_car),
            label: l10n.driver,
          ),
          NavigationDestination(
            icon: const Icon(Icons.handshake),
            label: l10n.negotiations,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person),
            label: l10n.profile,
          ),
        ],
      ),
    );
  }
}
