import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Haydovchining telefoni ham joyini shu oraliqda yuboradi.
const _refreshEvery = Duration(seconds: 5);

/// Shundan beri xabar kelmasa, mashinaning joyi eskirgan.
const _signalLostAfter = Duration(minutes: 1);

bool isCarSignalLost(DateTime updatedAt) =>
    DateTime.now().difference(updatedAt) > _signalLostAfter;

/// Mashina joyini qayta-qayta oladi. Hisob javobdan keyin boshlanadi: sekin
/// internetda yangi so'rov tugallanmagan eskisini bekor qilib yubormasin.
Future<T> followCar<T>(Ref ref, Future<T> request) async {
  try {
    return await request;
  } finally {
    if (ref.mounted) {
      final timer = Timer(_refreshEvery, ref.invalidateSelf);
      ref.onDispose(timer.cancel);
    }
  }
}
