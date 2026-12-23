import '../link/external_link.dart';
import 'geo_point.dart';

/// Hozirgi joydan [target] gacha mashinada yo'l.
Map<String, String> _route(GeoPoint target) => {
  'rtext': '~${target.lat},${target.lon}',
  'rtt': 'auto',
};

Uri yandexMapsAppLink(GeoPoint target) => Uri(
  scheme: 'yandexmaps',
  host: 'maps.yandex.ru',
  path: '/',
  queryParameters: _route(target),
);

Uri yandexMapsWebLink(GeoPoint target) =>
    Uri.https('yandex.ru', '/maps/', _route(target));

/// Ikki nuqta orasidagi yo'l, istalgan qurilmada ochiladi.
Uri yandexMapsRouteLink(GeoPoint from, GeoPoint to) => Uri.https(
  'yandex.ru',
  '/maps/',
  {'rtext': '${from.lat},${from.lon}~${to.lat},${to.lon}', 'rtt': 'auto'},
);

/// Yandex Maps ilovasida, u o'rnatilmagan bo'lsa brauzerda ochadi.
Future<void> openNavigator(GeoPoint target) async {
  if (await openExternalLink(yandexMapsAppLink(target))) return;
  await openExternalLink(yandexMapsWebLink(target));
}
