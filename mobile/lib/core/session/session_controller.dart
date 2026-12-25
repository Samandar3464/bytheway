import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/api_exception.dart';
import '../network/auth_api.dart';
import 'session.dart';
import 'session_store.dart';

/// Kirish holatining yagona manbai. `null` bo'lsa, foydalanuvchi kirmagan.
class SessionController extends AsyncNotifier<Session?> {
  Future<Session?>? _refreshing;

  @override
  Future<Session?> build() async {
    final refreshToken = await ref
        .watch(sessionStoreProvider)
        .readRefreshToken();
    // Access token birinchi so'rovda yangilanadi, internet yo'q bo'lsa ham
    // foydalanuvchi tizimdan chiqib ketmaydi.
    return refreshToken == null
        ? null
        : Session(accessToken: '', refreshToken: refreshToken);
  }

  /// Saqlangan sessiya o'qilishini kutadi. Qiymat [state] dan olinadi: kirish
  /// xabari kelgan paytda [future] hali eski qiymatni beradi.
  Future<Session?> current() async {
    await future;
    return state.value;
  }

  Future<void> start(Session session) => _save(session);

  Future<void> end() async {
    final session = state.value;
    await _clear();
    if (session == null) return;
    try {
      await ref.read(authApiProvider).logout(session.refreshToken);
    } on ApiException {
      // Telefonda chiqish bajarildi, serverdagi token muddati bilan o'chadi.
    }
  }

  /// Parallel so'rovlar bitta yangilashni kutadi: refresh token bir martalik.
  /// Token yaroqsiz bo'lsa, sessiya yopiladi va `null` qaytadi.
  Future<Session?> refresh() =>
      _refreshing ??= _refresh().whenComplete(() => _refreshing = null);

  Future<Session?> _refresh() async {
    final current = state.value;
    if (current == null) return null;
    final Session renewed;
    try {
      renewed = await ref.read(authApiProvider).refresh(current.refreshToken);
    } on ApiException catch (error) {
      if (!error.endsSession) rethrow;
      if (!_isStill(current)) return state.value;
      await _clear();
      return null;
    }
    // Javob kelguncha odam chiqib ketgan bo'lsa, u qayta kirgan bo'lib qolmasin.
    if (!_isStill(current)) return state.value;
    await _save(renewed);
    return renewed;
  }

  bool _isStill(Session session) => identical(state.value, session);

  /// Holat ombordan oldin o'zgaradi: yozish tugaguncha boshlangan chiqish yoki
  /// yangilash eski sessiyani ko'rmasin.
  Future<void> _save(Session session) async {
    state = AsyncData(session);
    await ref
        .read(sessionStoreProvider)
        .writeRefreshToken(session.refreshToken);
  }

  Future<void> _clear() async {
    state = const AsyncData(null);
    await ref.read(sessionStoreProvider).clear();
  }
}

final sessionProvider = AsyncNotifierProvider<SessionController, Session?>(
  SessionController.new,
);
