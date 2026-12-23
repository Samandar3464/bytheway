import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

/// Telefonning "ulashish" oynasi. Kimga yuborishni foydalanuvchi tanlaydi.
abstract interface class ShareSheet {
  Future<void> shareText(String text);
}

class SystemShareSheet implements ShareSheet {
  const SystemShareSheet();

  @override
  Future<void> shareText(String text) async {
    await SharePlus.instance.share(ShareParams(text: text));
  }
}

final shareSheetProvider = Provider<ShareSheet>(
  (ref) => const SystemShareSheet(),
);
