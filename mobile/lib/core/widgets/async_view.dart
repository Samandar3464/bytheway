import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../network/api_exception.dart';
import 'button_styles.dart';
import 'error_text.dart';
import 'skeleton_list.dart';
import 'state_message.dart';

/// Yuklanish va xato holatlarini hamma ekranda bir xil ko'rsatadi.
class AsyncView<T> extends StatelessWidget {
  const AsyncView({
    required this.value,
    required this.onRetry,
    required this.builder,
    super.key,
  });

  final AsyncValue<T> value;
  final VoidCallback onRetry;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) => switch (value) {
    AsyncValue(hasValue: true, :final value) => builder(value as T),
    AsyncValue(:final error?) => _ErrorView(error: error, onRetry: onRetry),
    _ => const SkeletonList(),
  };
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  bool get _isOffline => switch (error) {
    ApiException(:final code) => code == ApiException.network,
    _ => false,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: SingleChildScrollView(
        child: StateMessage(
          icon: _isOffline ? Icons.wifi_off : Icons.error_outline,
          title: errorText(l10n, error),
          hint: _isOffline ? l10n.errorNetworkHint : null,
          isError: true,
          action: FilledButton.icon(
            style: ButtonStyles.compact(context),
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: Text(l10n.retry),
          ),
        ),
      ),
    );
  }
}
