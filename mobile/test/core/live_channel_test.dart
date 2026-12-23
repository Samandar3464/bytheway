import 'dart:io';

import 'package:bytheway/core/live/live_channel.dart';
import 'package:bytheway/core/live/live_signal.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late HttpServer server;
  late WebSocketLiveChannel channel;

  setUp(() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    channel = WebSocketLiveChannel(
      Uri.parse('ws://127.0.0.1:${server.port}/ws'),
    );
    server.listen((request) async {
      final token = request.headers.value('Authorization');
      if (token != 'Bearer valid') {
        request.response.statusCode = HttpStatus.unauthorized;
        await request.response.close();
        return;
      }
      final socket = await WebSocketTransformer.upgrade(request);
      socket
        ..add('{"type":"SOMETHING_NEW"}')
        ..add('{"type":"OFFER_RECEIVED"}');
      await socket.close();
    });
  });

  tearDown(() => server.close(force: true));

  test('reads known signals and skips unknown ones', () async {
    final signals = await channel.connect('valid');

    expect(await signals.toList(), [LiveSignal.offerReceived]);
  });

  test('reports rejected token', () {
    expect(channel.connect('expired'), throwsA(isA<LiveUnauthorized>()));
  });
}
