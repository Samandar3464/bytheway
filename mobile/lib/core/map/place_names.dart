import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/api_client.dart';
import 'geo_point.dart';

/// Nuqtaning ko'chasi, bino raqami va nomi. Hech biri topilmasa, `null`.
final placeNameProvider = FutureProvider.autoDispose.family<String?, GeoPoint>((
  ref,
  point,
) async {
  final place = await ref
      .watch(apiClientProvider)
      .post('/api/v1/place-names', point.toJson());
  // Manzil o'zgarmaydi, ro'yxatga qaytilganda qayta so'ralmaydi. Ko'cha servisi
  // javob bermagan bo'lsa, nom chala va keyingi safar yana so'raladi.
  if (place['complete'] != false) ref.keepAlive();
  return place['name'] as String?;
});
