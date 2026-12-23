import '../core/map/geo_point.dart';

/// Qiymatlar `--dart-define-from-file=config/dev.json` orqali beriladi.
abstract final class AppConfig {
  static const apiUrl = String.fromEnvironment('API_URL');
  static const mapkitApiKey = String.fromEnvironment('MAPKIT_API_KEY');

  /// Tarqatilgan ilovada ham boshqa plitka serveriga o'tish oson bo'lsin.
  static const liveMapTilesUrl = String.fromEnvironment(
    'LIVE_MAP_TILES_URL',
    defaultValue: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
  );

  /// Plitka serveri so'rov qaysi ilovadan kelganini shu nomdan biladi.
  static const packageName = 'uz.bytheway.app';

  /// Birinchi nuqta tanlanguncha xarita Toshkent markazidan ochiladi.
  static const defaultMapCenter = GeoPoint(lat: 41.3111, lon: 69.2797);
}
