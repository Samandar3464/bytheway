import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/session/session_controller.dart';
import '../data/api_profile_repository.dart';
import '../domain/profile.dart';

class ProfileViewModel extends AsyncNotifier<Profile> {
  @override
  Future<Profile> build() {
    // Boshqa hisob bilan kirilganda eski profil ko'rinib qolmasligi kerak.
    ref.watch(sessionProvider.select((session) => session.value != null));
    return ref.watch(profileRepositoryProvider).load();
  }

  Future<void> save({
    required String name,
    required ProfileLanguage language,
  }) async {
    final updated = await ref
        .read(profileRepositoryProvider)
        .update(name: name, language: language);
    state = AsyncData(updated);
  }
}

final profileProvider = AsyncNotifierProvider<ProfileViewModel, Profile>(
  ProfileViewModel.new,
);
