import 'package:dio/dio.dart';

/// A user-facing error produced by the API layer. The message is safe to show
/// in a snackbar; stack traces and raw responses stay out of the UI.
class ApiException implements Exception {
  ApiException(this.message, {this.statusCode, this.code});

  final String message;
  final int? statusCode;

  /// Stable machine-readable error code from the API, when provided
  /// (for example `ORDER_EXPIRED`).
  final String? code;

  factory ApiException.fromDio(DioException error) {
    final status = error.response?.statusCode;
    final data = error.response?.data;

    if (data is Map && data['message'] is String) {
      return ApiException(
        data['message'] as String,
        statusCode: status,
        code: data['code'] is String ? data['code'] as String : null,
      );
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return ApiException(
          'Koneksi ke server terlalu lama. Periksa jaringan Anda.',
          statusCode: status,
        );
      case DioExceptionType.connectionError:
        return ApiException(
          'Tidak dapat terhubung ke server. Pastikan backend berjalan.',
          statusCode: status,
        );
      case DioExceptionType.cancel:
        return ApiException('Permintaan dibatalkan.', statusCode: status);
      case DioExceptionType.badCertificate:
        return ApiException(
          'Sertifikat server tidak valid.',
          statusCode: status,
        );
      case DioExceptionType.badResponse:
        return ApiException(
          status == 401
              ? 'Sesi Anda berakhir. Silakan masuk kembali.'
              : 'Server mengembalikan respons yang tidak valid.',
          statusCode: status,
        );
      case DioExceptionType.unknown:
        return ApiException(
          'Terjadi kesalahan saat menghubungi server.',
          statusCode: status,
        );
    }
  }

  @override
  String toString() => message;
}
