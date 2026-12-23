import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Kirishdan oldin tanlangan til telefonda turadi: profil hali yo'q.
abstract interface class LanguageStore {
  Future<String?> read();
  Future<void> write(String code);
}

/// Token saqlanadigan ombor ishlatiladi, bitta qiymat uchun yangi kutubxona
/// kerak emas.
class DeviceLanguageStore implements LanguageStore {
  static const _key = 'language';
  static const _storage = FlutterSecureStorage();

  @override
  Future<String?> read() => _storage.read(key: _key);

  @override
  Future<void> write(String code) => _storage.write(key: _key, value: code);
}

final languageStoreProvider = Provider<LanguageStore>(
  (_) => DeviceLanguageStore(),
);
