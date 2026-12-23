import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

enum Preference { language, role }

/// Shu telefonga tegishli tanlovlar: serverda ularning o'rni yo'q.
abstract interface class PreferenceStore {
  Future<String?> read(Preference preference);
  Future<void> write(Preference preference, String value);
}

/// Token saqlanadigan ombor ishlatiladi, ikkita qiymat uchun yangi kutubxona
/// kerak emas.
class DevicePreferenceStore implements PreferenceStore {
  static const _storage = FlutterSecureStorage();

  @override
  Future<String?> read(Preference preference) =>
      _storage.read(key: preference.name);

  @override
  Future<void> write(Preference preference, String value) =>
      _storage.write(key: preference.name, value: value);
}

final preferenceStoreProvider = Provider<PreferenceStore>(
  (_) => DevicePreferenceStore(),
);
