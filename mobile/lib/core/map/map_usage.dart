import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../network/api_client.dart';
import 'map_service.dart';

/// Ekrandagi xarita. Bepul Yandex kuniga cheklangan sondagi foydalanuvchiga
/// ruxsat beradi, shuning uchun har ochilish serverga aytiladi.
class TrackedMap extends ConsumerStatefulWidget {
  const TrackedMap({required this.builder, super.key});

  final Widget Function(MapService map) builder;

  @override
  ConsumerState<TrackedMap> createState() => _TrackedMapState();
}

class _TrackedMapState extends ConsumerState<TrackedMap> {
  @override
  void initState() {
    super.initState();
    // Yetib bormasa ham xarita ishlayveradi, keyingi ochilishda sanaladi.
    ref.read(apiClientProvider).post('/api/v1/map-openings').ignore();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(ref.watch(mapServiceProvider));
}
