import '../core/map/geo_point.dart';

/// Qiymatlar `--dart-define-from-file=config/dev.json` orqali beriladi.
abstract final class AppConfig {
  static const apiUrl = String.fromEnvironment('API_URL');
  static const telegramClientId = String.fromEnvironment('TELEGRAM_CLIENT_ID');
  static const mapkitApiKey = String.fromEnvironment('MAPKIT_API_KEY');

  /// Birinchi nuqta tanlanguncha xarita Toshkent markazidan ochiladi.
  static const defaultMapCenter = GeoPoint(lat: 41.3111, lon: 69.2797);
}
