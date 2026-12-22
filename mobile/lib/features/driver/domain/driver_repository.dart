import 'driver_verification.dart';

abstract interface class DriverRepository {
  /// Ariza hali yuborilmagan bo'lsa, `null` qaytadi.
  Future<DriverVerification?> load();
  Future<DriverVerification> submit(DriverApplication application);
}
