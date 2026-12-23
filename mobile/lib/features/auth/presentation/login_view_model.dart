import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/language/language_controller.dart';
import '../../../core/link/external_link.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/auth_api.dart';
import '../../../core/session/session_controller.dart';
import '../../../core/session/started_login.dart';

/// [started] bo'sh bo'lsa raqam, aks holda kod so'raladi.
class LoginState {
  const LoginState({this.started, this.isLoading = false, this.error});

  final StartedLogin? started;
  final bool isLoading;
  final Object? error;
}

class LoginViewModel extends Notifier<LoginState> {
  @override
  LoginState build() => const LoginState();

  Future<void> requestCode(String phone) => _run(() async {
    final started = await ref.read(authApiProvider).startLogin(phone);
    return LoginState(started: started);
  });

  Future<void> enterCode(String code) => _run(() async {
    final session = await ref
        .read(authApiProvider)
        .confirmLogin(state.started!.id, code, ref.read(languageProvider));
    await ref.read(sessionProvider.notifier).start(session);
    return const LoginState();
  });

  Future<void> openBot() async {
    final started = state.started!;
    final isOpened = await ref.read(externalLinkProvider)(started.botUrl);
    if (isOpened || !ref.mounted) return;
    state = LoginState(
      started: started,
      error: const ApiException('TELEGRAM_NOT_OPENED'),
    );
  }

  void changePhone() => state = const LoginState();

  Future<void> _run(Future<LoginState> Function() action) async {
    if (state.isLoading) return;
    final started = state.started;
    state = LoginState(started: started, isLoading: true);
    LoginState next;
    try {
      next = await action();
    } on ApiException catch (error) {
      final isExpired = error.code == 'LOGIN_REQUEST_EXPIRED';
      next = LoginState(started: isExpired ? null : started, error: error);
    }
    if (ref.mounted) state = next;
  }
}

final loginProvider = NotifierProvider.autoDispose<LoginViewModel, LoginState>(
  LoginViewModel.new,
);
