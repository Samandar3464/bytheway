/// Qiymatlar `--dart-define-from-file=config/dev.json` orqali beriladi.
abstract final class AppConfig {
  static const apiUrl = String.fromEnvironment('API_URL');
  static const telegramClientId = String.fromEnvironment('TELEGRAM_CLIENT_ID');
}
