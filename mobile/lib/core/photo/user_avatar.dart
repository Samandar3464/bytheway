import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../network/api_client.dart';

/// Rasm o'zgarsa, ID ham o'zgaradi, shuning uchun bir marta yuklash yetarli.
final _photoProvider = FutureProvider.family<Uint8List, String>(
  (ref, id) => ref.watch(apiClientProvider).getBytes('/api/v1/photos/$id'),
);

/// Odamning rasmi. Rasm yo'q yoki hali yuklanmagan bo'lsa, ismining bosh harfi.
class UserAvatar extends ConsumerWidget {
  const UserAvatar({
    required this.name,
    required this.photoId,
    this.size = smallSize,
    super.key,
  });

  static const smallSize = 40.0;
  static const _initialScale = 0.45;
  static const largeSize = 96.0;

  final String name;
  final String? photoId;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = photoId;
    final photo = id == null ? null : ref.watch(_photoProvider(id)).value;
    return ExcludeSemantics(
      child: ClipOval(
        child: SizedBox.square(
          dimension: size,
          child: photo == null
              ? _initial(context)
              : Image.memory(
                  photo,
                  fit: BoxFit.cover,
                  cacheWidth: (size * MediaQuery.devicePixelRatioOf(context))
                      .round(),
                  gaplessPlayback: true,
                  errorBuilder: (context, _, _) => _initial(context),
                ),
        ),
      ),
    );
  }

  Widget _initial(BuildContext context) {
    final theme = Theme.of(context);
    return ColoredBox(
      color: theme.colorScheme.primaryContainer,
      child: Center(
        child: Text(
          name.characters.take(1).toString().toUpperCase(),
          textScaler: TextScaler.noScaling,
          style: theme.textTheme.titleLarge!.copyWith(
            fontSize: size * _initialScale,
            color: theme.colorScheme.onPrimaryContainer,
          ),
        ),
      ),
    );
  }
}
