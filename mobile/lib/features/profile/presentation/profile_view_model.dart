import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/language/language_controller.dart';
import '../../../core/session/session_controller.dart';
import '../data/api_profile_repository.dart';
import '../domain/profile.dart';

class ProfileViewModel extends AsyncNotifier<Profile> {
  @override
  Future<Profile> build() async {
    // Boshqa hisob bilan kirilganda eski profil ko'rinib qolmasligi kerak.
    ref.watch(sessionProvider.select((session) => session.value != null));
    return _use(await ref.watch(profileRepositoryProvider).load());
  }

  Future<void> save(PersonalDetails details) async => state = AsyncData(
    _use(await ref.read(profileRepositoryProvider).update(details)),
  );

  /// Til profildan telefonga ko'chadi: chiqqandan keyin ham o'zgarmasin.
  Profile _use(Profile profile) {
    unawaited(ref.read(languageProvider.notifier).choose(profile.language));
    return profile;
  }

  Future<void> changePhoto(String path) async => state = AsyncData(
    await ref.read(profileRepositoryProvider).changePhoto(path),
  );

  Future<void> removePhoto() async => state = AsyncData(
    await ref.read(profileRepositoryProvider).removePhoto(),
  );
}

final profileProvider = AsyncNotifierProvider<ProfileViewModel, Profile>(
  ProfileViewModel.new,
);
