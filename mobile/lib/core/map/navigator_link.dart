import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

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

/// Yandex Maps ilovasida, u o'rnatilmagan bo'lsa brauzerda ochadi.
Future<void> openNavigator(GeoPoint target) async {
  if (await _launch(yandexMapsAppLink(target))) return;
  await _launch(yandexMapsWebLink(target));
}

Future<bool> _launch(Uri link) async {
  try {
    return await launchUrl(link, mode: LaunchMode.externalApplication);
  } on PlatformException {
    return false; // Android ilova topilmaganda xato qaytaradi
  }
}
