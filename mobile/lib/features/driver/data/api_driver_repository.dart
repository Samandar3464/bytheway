import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../domain/driver_repository.dart';
import '../domain/driver_verification.dart';

class ApiDriverRepository implements DriverRepository {
  const ApiDriverRepository(this._api);

  static const _path = '/api/v1/driver/verification';

  final ApiClient _api;

  @override
  Future<DriverVerification?> load() async {
    try {
      return DriverVerification.fromJson(await _api.get(_path));
    } on ApiException catch (error) {
      if (error.code == 'VERIFICATION_NOT_FOUND') return null;
      rethrow;
    }
  }

  @override
  Future<DriverVerification> submit(DriverApplication application) async =>
      DriverVerification.fromJson(
        await _api.postForm(_path, () => _formOf(application)),
      );

  static FormData _formOf(DriverApplication application) => FormData.fromMap({
    ...application.vehicle.toJson(),
    'driverLicense': MultipartFile.fromFileSync(application.driverLicensePath),
    'vehicleRegistration': MultipartFile.fromFileSync(
      application.vehicleRegistrationPath,
    ),
  });
}

final driverRepositoryProvider = Provider<DriverRepository>(
  (ref) => ApiDriverRepository(ref.watch(apiClientProvider)),
);
