import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/api_driver_repository.dart';
import '../domain/driver_verification.dart';

class DriverViewModel extends AsyncNotifier<DriverVerification?> {
  @override
  Future<DriverVerification?> build() =>
      ref.watch(driverRepositoryProvider).load();

  Future<void> submit(DriverApplication application) async {
    final submitted = await ref
        .read(driverRepositoryProvider)
        .submit(application);
    if (ref.mounted) state = AsyncData(submitted);
  }
}

/// Ekran yopilsa tozalanadi, keyingi ochilishda holat serverdan olinadi.
final driverProvider =
    AsyncNotifierProvider.autoDispose<DriverViewModel, DriverVerification?>(
      DriverViewModel.new,
    );
