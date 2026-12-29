import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:smartpass_mobile/app/modules/server_settings/server_health_probe.dart';

class _OfflineAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    throw DioException(
      requestOptions: options,
      type: DioExceptionType.connectionError,
      error: 'offline',
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late Dio dio;
  late DioAdapter adapter;
  RequestOptions? captured;

  setUp(() {
    captured = null;
    dio = Dio();
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          captured = options;
          handler.next(options);
        },
      ),
    );
    adapter = DioAdapter(dio: dio);
    dio.httpClientAdapter = adapter;
  });

  test('healthz 200 ok berarti server siap', () async {
    adapter.onGet('/healthz', (server) => server.reply(200, {'status': 'ok'}));

    await HttpServerProbe(dio: dio).check('https://tunnel.test');

    expect(captured?.uri.toString(), 'https://tunnel.test/healthz');
    expect(captured?.headers['Authorization'], isNull);
  });

  test('healthz 503 down menjelaskan database belum siap', () async {
    adapter.onGet(
      '/healthz',
      (server) => server.reply(503, {'status': 'down'}),
    );

    await expectLater(
      HttpServerProbe(dio: dio).check('https://tunnel.test'),
      throwsA(
        isA<ServerConfigException>().having(
          (error) => error.message,
          'message',
          contains('database'),
        ),
      ),
    );
  });

  test(
    'status Cloudflare 530 menjelaskan tunnel tidak menjangkau server',
    () async {
      adapter.onGet(
        '/healthz',
        (server) => server.reply(530, '<html>origin down</html>'),
      );

      await expectLater(
        HttpServerProbe(dio: dio).check('https://tunnel.test'),
        throwsA(
          isA<ServerConfigException>().having(
            (error) => error.message,
            'message',
            contains('cloudflared'),
          ),
        ),
      );
    },
  );

  test(
    'kegagalan koneksi menjelaskan backend dan tunnel harus berjalan',
    () async {
      dio.httpClientAdapter = _OfflineAdapter();

      await expectLater(
        HttpServerProbe(dio: dio).check('https://tunnel.test'),
        throwsA(
          isA<ServerConfigException>().having(
            (error) => error.message,
            'message',
            contains('cloudflared'),
          ),
        ),
      );
    },
  );
}
