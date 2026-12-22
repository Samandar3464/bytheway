import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/auth_api.dart';
import '../../../core/session/session_controller.dart';
import '../data/sdk_telegram_sign_in.dart';

class LoginViewModel extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> signIn() async {
    if (state.isLoading) return;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final idToken = await ref.read(telegramSignInProvider).requestIdToken();
      if (idToken == null) return;
      final session = await ref
          .read(authApiProvider)
          .loginWithTelegram(idToken);
      await ref.read(sessionProvider.notifier).start(session);
    });
  }
}

final loginProvider = AsyncNotifierProvider<LoginViewModel, void>(
  LoginViewModel.new,
);
