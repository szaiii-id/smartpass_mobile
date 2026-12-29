import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:smartpass_mobile/app/core/network/api_exception.dart';
import 'package:smartpass_mobile/app/data/providers/api_provider.dart';

void main() {
  late Dio dio;
  late DioAdapter adapter;
  late HttpApiProvider provider;

  setUp(() {
    dio = Dio(BaseOptions(baseUrl: 'http://localhost:8000'));
    adapter = DioAdapter(dio: dio);
    dio.httpClientAdapter = adapter;
    provider = HttpApiProvider(dio: dio);
  });

  test('login parses token and nested user', () async {
    adapter.onPost(
      '/api/v1/login',
      (server) => server.reply(200, {
        'token': 'abc123',
        'user': {
          'id': 1,
          'name': 'Customer Demo',
          'email': 'customer@smartpass.id',
          'role': 'customer',
        },
      }),
      data: {'email': 'customer@smartpass.id', 'password': 'password123'},
    );

    final result = await provider.login('customer@smartpass.id', 'password123');

    expect(result.token, 'abc123');
    expect(result.user.id, 1);
    expect(result.user.role, 'customer');
  });

  test('login 401 becomes a user-facing ApiException', () async {
    adapter.onPost(
      '/api/v1/login',
      (server) => server.reply(401, {'message': 'Email atau password salah'}),
      data: {'email': 'wrong@smartpass.id', 'password': 'wrong'},
    );

    await expectLater(
      provider.login('wrong@smartpass.id', 'wrong'),
      throwsA(
        isA<ApiException>()
            .having((e) => e.statusCode, 'statusCode', 401)
            .having((e) => e.message, 'message', 'Email atau password salah'),
      ),
    );
  });

  test('validateTicket parses a 422 used-ticket response', () async {
    adapter.onPost(
      '/api/v1/tickets/validate',
      (server) => server.reply(422, {
        'valid': false,
        'message': 'Tiket sudah digunakan',
        'buyer_name': 'Customer Demo',
        'event_title': 'Konser Musik',
        'used_at': '2026-12-20 18:45:12',
      }),
      data: {'ticket_code': '550e8400-e29b-41d4-a716-446655440000'},
    );

    final result = await provider.validateTicket(
      '550e8400-e29b-41d4-a716-446655440000',
    );

    expect(result.valid, isFalse);
    expect(result.message, 'Tiket sudah digunakan');
    expect(result.usedAt, '2026-12-20 18:45:12');
  });

  test('getEvents returns an empty list for an empty data array', () async {
    adapter.onGet(
      '/api/v1/events',
      (server) => server.reply(200, {'data': []}),
    );

    final result = await provider.getEvents();

    expect(result, isEmpty);
  });
}
