import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/role/role_controller.dart';
import '../../../l10n/app_localizations.dart';

/// Tartibi router'dagi bo'limlar tartibi bilan bir xil.
enum HomeBranch { rideRequests, trips, negotiations, profile }

/// Pastda faqat tanlangan rolning bo'limi turadi, rol profilda almashtiriladi.
class HomeShell extends ConsumerWidget {
  const HomeShell({required this.shell, super.key});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final ownBranch = switch (ref.watch(roleProvider)) {
      Role.passenger => HomeBranch.rideRequests,
      Role.driver => HomeBranch.trips,
    };
    final branches = [ownBranch, HomeBranch.negotiations, HomeBranch.profile];
    final current = HomeBranch.values[shell.currentIndex];
    return Scaffold(
      body: shell,
      bottomNavigationBar: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
        ),
        child: NavigationBar(
          // Rol almashgan lahzada boshqa rolning bo'limi hali ochiq bo'ladi.
          selectedIndex: max(0, branches.indexOf(current)),
          onDestinationSelected: (index) =>
              shell.goBranch(branches[index].index),
          destinations: [
            for (final branch in branches) _destination(l10n, branch),
          ],
        ),
      ),
    );
  }

  NavigationDestination _destination(
    AppLocalizations l10n,
    HomeBranch branch,
  ) => switch (branch) {
    HomeBranch.rideRequests => NavigationDestination(
      icon: const Icon(Icons.hail),
      label: l10n.passenger,
    ),
    HomeBranch.trips => NavigationDestination(
      icon: const Icon(Icons.directions_car_outlined),
      selectedIcon: const Icon(Icons.directions_car),
      label: l10n.driver,
    ),
    HomeBranch.negotiations => NavigationDestination(
      icon: const Icon(Icons.handshake_outlined),
      selectedIcon: const Icon(Icons.handshake),
      label: l10n.negotiations,
    ),
    HomeBranch.profile => NavigationDestination(
      icon: const Icon(Icons.person_outline),
      selectedIcon: const Icon(Icons.person),
      label: l10n.profile,
    ),
  };
}
