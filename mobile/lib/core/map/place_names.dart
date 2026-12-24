import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/api_client.dart';
import 'geo_point.dart';

/// Nuqtaga eng yaqin ko'cha nomi. Nomli ko'cha bo'lmasa, `null`.
final placeNameProvider = FutureProvider.autoDispose.family<String?, GeoPoint>((
  ref,
  point,
) async {
  final place = await ref
      .watch(apiClientProvider)
      .post('/api/v1/place-names', point.toJson());
  // Ko'cha nomi o'zgarmaydi, ro'yxatga qaytilganda qayta so'ralmaydi.
  ref.keepAlive();
  return place['name'] as String?;
});
