import 'package:dio/dio.dart';
import 'package:path/path.dart' as p;

import '../../core/network/api_exception.dart';
import '../../core/network/dio_client.dart';
import '../models/api_results.dart';
import '../models/event_model.dart';
import '../models/order_model.dart';
import '../models/ticket_model.dart';
import '../models/user_model.dart';

/// Contract used by repositories. It is deliberately abstract so tests can use
/// a fake without spinning up Dio or a platform HTTP stack.
abstract class ApiProvider {
  Future<LoginResult> login(String email, String password);
  Future<void> logout();
  Future<List<EventModel>> getEvents({String? search});
  Future<OrderModel> createOrder({required int eventId, required int quantity});
  Future<PayResult> payOrder({
    required int orderId,
    required String filePath,
    void Function(int sent, int total)? onProgress,
  });
  Future<List<TicketModel>> getMyTickets();
  Future<ValidationResult> validateTicket(String ticketCode);
}

/// Optional capability for revoking a token after local storage has already
/// been cleared (local-first logout). Test fakes can ignore it.
abstract interface class TokenLogoutProvider {
  Future<void> logoutWithToken(String token);
}

class HttpApiProvider implements ApiProvider, TokenLogoutProvider {
  HttpApiProvider({Dio? dio}) : _dio = dio ?? DioClient.instance.dio;

  final Dio _dio;

  @override
  Future<LoginResult> login(String email, String password) async {
    try {
      final response = await _dio.post(
        '/api/v1/login',
        data: {'email': email, 'password': password},
      );
      final body = _asMap(response.data);
      final user = _asMap(body['user']);
      return LoginResult(
        token: body['token']?.toString() ?? '',
        user: UserModel.fromJson(user),
      );
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _dio.post('/api/v1/logout');
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  @override
  Future<void> logoutWithToken(String token) async {
    try {
      await _dio.post(
        '/api/v1/logout',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  @override
  Future<List<EventModel>> getEvents({String? search}) async {
    try {
      final query = search?.trim();
      final response = await _dio.get(
        '/api/v1/events',
        queryParameters: (query == null || query.isEmpty)
            ? null
            : {'search': query},
      );
      final data = _asMap(response.data)['data'];
      if (data is! List) return const [];
      return data
          .whereType<Map>()
          .map((item) => EventModel.fromJson(Map<String, dynamic>.from(item)))
          .toList(growable: false);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  @override
  Future<OrderModel> createOrder({
    required int eventId,
    required int quantity,
  }) async {
    try {
      final response = await _dio.post(
        '/api/v1/orders',
        data: {'event_id': eventId, 'quantity': quantity},
      );
      return OrderModel.fromJson(_asMap(_asMap(response.data)['data']));
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  @override
  Future<PayResult> payOrder({
    required int orderId,
    required String filePath,
    void Function(int sent, int total)? onProgress,
  }) async {
    try {
      final form = FormData.fromMap({
        'payment_proof': await MultipartFile.fromFile(
          filePath,
          filename: p.basename(filePath),
        ),
      });
      final response = await _dio.post(
        '/api/v1/orders/$orderId/pay',
        data: form,
        onSendProgress: onProgress,
      );
      final body = _asMap(_asMap(response.data)['data']);
      final tickets = body['tickets'];
      return PayResult(
        orderId: (body['order_id'] as num?)?.toInt() ?? orderId,
        status: body['status']?.toString() ?? 'paid',
        tickets: tickets is List
            ? tickets
                  .whereType<Map>()
                  .map(
                    (item) =>
                        TicketBrief.fromJson(Map<String, dynamic>.from(item)),
                  )
                  .toList(growable: false)
            : const [],
      );
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  @override
  Future<List<TicketModel>> getMyTickets() async {
    try {
      final response = await _dio.get('/api/v1/my-tickets');
      final data = _asMap(response.data)['data'];
      if (data is! List) return const [];
      return data
          .whereType<Map>()
          .map((item) => TicketModel.fromJson(Map<String, dynamic>.from(item)))
          .toList(growable: false);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  @override
  Future<ValidationResult> validateTicket(String ticketCode) async {
    try {
      final response = await _dio.post(
        '/api/v1/tickets/validate',
        data: {'ticket_code': ticketCode},
      );
      return ValidationResult.fromJson(_asMap(response.data));
    } on DioException catch (error) {
      // A used/invalid ticket is a normal 422 response, not an exception.
      if (error.response?.statusCode == 422 && error.response?.data is Map) {
        return ValidationResult.fromJson(
          Map<String, dynamic>.from(error.response!.data as Map),
        );
      }
      throw ApiException.fromDio(error);
    }
  }

  Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return const {};
  }
}
