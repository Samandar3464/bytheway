import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../preferences/preference_store.dart';
import '../session/session_controller.dart';

enum Role { passenger, driver }

/// Odam hozir ilovadan kim sifatida foydalanyapti. Pastki bo'limlar shunga
/// qarab chiqadi. Bitta hisobda ikkala rol ham ishlayveradi.
class RoleController extends Notifier<Role> {
  bool _chosen = false;

  @override
  Role build() {
    ref.listen(sessionProvider, (before, now) {
      // Keyingi hisob egasi haydovchi bo'lmasligi mumkin.
      final loggedOut = before?.value != null && now.value == null;
      if (loggedOut) unawaited(choose(Role.passenger));
    });
    unawaited(_restore());
    return Role.passenger;
  }

  Future<void> choose(Role role) async {
    _chosen = true;
    if (role == state) return;
    state = role;
    await ref.read(preferenceStoreProvider).write(Preference.role, role.name);
  }

  Future<void> _restore() async {
    final name = await ref.read(preferenceStoreProvider).read(Preference.role);
    if (ref.mounted && !_chosen) {
      state = Role.values.asNameMap()[name] ?? Role.passenger;
    }
  }
}

final roleProvider = NotifierProvider<RoleController, Role>(RoleController.new);
