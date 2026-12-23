import 'dart:async';
import 'dart:io';

import 'package:geolocator/geolocator.dart';

import '../map/geo_point.dart';
import 'location_source.dart';

/// Safar ilova ochiq turganda boshlanadi, shuning uchun "faqat ishlatganda"
/// ruxsati yetadi: Android'da foreground service, iOS'da fon rejimi ishlaydi.
class DeviceLocationSource implements LocationSource {
  const DeviceLocationSource();

  static const _interval = Duration(seconds: 5);
  static const _searchLimit = Duration(seconds: 15);

  @override
  Future<bool> ensureAllowed() async {
    if (await Geolocator.checkPermission() == LocationPermission.denied) {
      await Geolocator.requestPermission();
    }
    return isAllowed();
  }

  @override
  Future<bool> isAllowed() async {
    if (!await Geolocator.isLocationServiceEnabled()) return false;
    final permission = await Geolocator.checkPermission();
    return permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always;
  }

  @override
  Future<GeoPoint?> current() async {
    try {
      return _pointOf(
        await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(timeLimit: _searchLimit),
        ),
      );
    } on TimeoutException {
      return null; // bino ichida GPS signali kelmasligi mumkin
    } on LocationServiceDisabledException {
      return null;
    }
  }

  @override
  Stream<GeoPoint> watch({
    required String notificationTitle,
    required String notificationText,
  }) => Geolocator.getPositionStream(
    locationSettings: Platform.isIOS
        ? AppleSettings(
            activityType: ActivityType.automotiveNavigation,
            showBackgroundLocationIndicator: true,
          )
        : AndroidSettings(
            intervalDuration: _interval,
            foregroundNotificationConfig: ForegroundNotificationConfig(
              notificationTitle: notificationTitle,
              notificationText: notificationText,
              notificationChannelName: notificationTitle,
              enableWakeLock: true,
              setOngoing: true,
            ),
          ),
  ).map(_pointOf);

  static GeoPoint _pointOf(Position position) =>
      GeoPoint(lat: position.latitude, lon: position.longitude);
}
