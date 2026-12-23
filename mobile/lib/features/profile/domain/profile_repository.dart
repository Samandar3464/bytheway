import 'profile.dart';

abstract interface class ProfileRepository {
  Future<Profile> load();
  Future<Profile> update({
    required String name,
    required ProfileLanguage language,
  });
  Future<Profile> changePhoto(String path);
  Future<Profile> removePhoto();
}
