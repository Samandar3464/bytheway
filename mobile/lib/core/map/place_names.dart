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
  final name = place['name'] as String?;
  // Manzil o'zgarmaydi, ro'yxatga qaytilganda qayta so'ralmaydi. Nomsiz javob
  // esa saqlanmaydi: server nomni vaqtincha topolmagan bo'lishi mumkin.
  if (name != null) ref.keepAlive();
  return name;
});
