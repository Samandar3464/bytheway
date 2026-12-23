import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../domain/profile.dart';
import '../domain/profile_repository.dart';

class ApiProfileRepository implements ProfileRepository {
  const ApiProfileRepository(this._api);

  static const _path = '/api/v1/me';
  static const _photoPath = '$_path/photo';

  final ApiClient _api;

  @override
  Future<Profile> load() async => Profile.fromJson(await _api.get(_path));

  @override
  Future<Profile> update(PersonalDetails details) async => Profile.fromJson(
    await _api.put(_path, {
      'firstName': details.firstName,
      'lastName': details.lastName,
      'birthDate': details.birthDate?.toIso8601String().substring(0, 10),
      'language': details.language.code,
    }),
  );

  @override
  Future<Profile> changePhoto(String path) async => Profile.fromJson(
    await _api.putForm(
      _photoPath,
      () => FormData.fromMap({'photo': MultipartFile.fromFileSync(path)}),
    ),
  );

  @override
  Future<Profile> removePhoto() async =>
      Profile.fromJson(await _api.delete(_photoPath));
}

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ApiProfileRepository(ref.watch(apiClientProvider)),
);
