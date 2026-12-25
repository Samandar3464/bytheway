import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Server soati. Muddatlar serverda belgilanadi, telefon soati esa noto'g'ri
/// qo'yilgan bo'lishi mumkin.
class ServerClock {
  Duration _ahead = Duration.zero;

  DateTime now() => DateTime.now().add(_ahead);

  /// [dateHeader] javobning `Date` sarlavhasi. O'qib bo'lmasa, oldingi farq
  /// qoladi.
  void sync(String? dateHeader) {
    if (dateHeader == null) return;
    try {
      _ahead = HttpDate.parse(dateHeader).difference(DateTime.now());
    } on HttpException {
      return;
    }
  }
}

final serverClockProvider = Provider<ServerClock>((_) => ServerClock());
