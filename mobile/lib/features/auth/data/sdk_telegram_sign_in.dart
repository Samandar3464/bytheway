import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:telegram_login/telegram_login.dart';

import '../../../app/config.dart';
import '../../../core/network/api_exception.dart';
import '../domain/telegram_sign_in.dart';

class SdkTelegramSignIn implements TelegramSignIn {
  final _telegram = TelegramLogin();

  @override
  Future<String?> requestIdToken() async {
    try {
      if (!_telegram.isConfigured) await _telegram.configure(_configuration());
      return (await _telegram.login()).idToken;
    } on TelegramLoginError catch (error) {
      switch (error.code) {
        case TelegramLoginErrorCode.cancelled:
          return null;
        case TelegramLoginErrorCode.networkError:
          throw const ApiException(ApiException.network);
        default:
          debugPrint('Telegram Login: ${error.code.name}');
          throw const ApiException('TELEGRAM_FAILED');
      }
    }
  }

  static TelegramLoginConfiguration _configuration() {
    const clientId = AppConfig.telegramClientId;
    final isIos = defaultTargetPlatform == TargetPlatform.iOS;
    return TelegramLoginConfiguration(
      clientId: clientId,
      redirectUri: isIos
          ? 'bytheway://auth'
          : 'https://app$clientId-login.tg.dev',
      scopes: const ['openid', 'profile', 'phone'],
      fallbackScheme: isIos ? 'bytheway' : null,
    );
  }
}

final telegramSignInProvider = Provider<TelegramSignIn>(
  (_) => SdkTelegramSignIn(),
);
