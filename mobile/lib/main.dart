import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';

void main() {
  runApp(
    // Qayta urinishni foydalanuvchi tugma bilan boshlaydi, Riverpod o'zi emas.
    ProviderScope(retry: (_, _) => null, child: const ByTheWayApp()),
  );
}
