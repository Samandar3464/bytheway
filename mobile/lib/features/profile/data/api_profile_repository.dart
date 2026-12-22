import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../domain/profile.dart';
import '../domain/profile_repository.dart';

class ApiProfileRepository implements ProfileRepository {
  const ApiProfileRepository(this._api);

  static const _path = '/api/v1/me';

  final ApiClient _api;

  @override
  Future<Profile> load() async => Profile.fromJson(await _api.get(_path));

  @override
  Future<Profile> update({
    required String name,
    required ProfileLanguage language,
  }) async => Profile.fromJson(
    await _api.put(_path, {'name': name, 'language': language.code}),
  );
}

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ApiProfileRepository(ref.watch(apiClientProvider)),
);
