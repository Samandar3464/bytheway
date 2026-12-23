import 'profile.dart';

abstract interface class ProfileRepository {
  Future<Profile> load();
  Future<Profile> update(PersonalDetails details);
  Future<Profile> changePhoto(String path);
  Future<Profile> removePhoto();
}
