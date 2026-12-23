import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/api_client.dart';

class PushApi {
  const PushApi(this._api);

  final ApiClient _api;

  Future<void> register(String installationId) =>
      _api.post('/api/v1/push-devices', {'installationId': installationId});
}

final pushApiProvider = Provider<PushApi>(
  (ref) => PushApi(ref.watch(apiClientProvider)),
);
