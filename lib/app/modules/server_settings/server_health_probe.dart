import 'package:dio/dio.dart';

class ServerConfigException implements Exception {
  const ServerConfigException(this.message);

  final String message;

  @override
  String toString() => message;
}

typedef ServerProbe = Future<void> Function(String baseUrl);

/// Memeriksa `/healthz` lewat klien Dio terpisah tanpa token atau interceptor
/// aplikasi, sehingga alamat kandidat tidak pernah menerima kredensial sesi.
class HttpServerProbe {
  HttpServerProbe({this.dio});

  final Dio? dio;

  Future<void> check(String baseUrl) async {
    final dio = this.dio ?? Dio();
    dio.options
      ..baseUrl = baseUrl
      ..connectTimeout = const Duration(seconds: 8)
      ..receiveTimeout = const Duration(seconds: 8)
      ..sendTimeout = const Duration(seconds: 8)
      ..headers = const {'Accept': 'application/json'}
      ..validateStatus = (_) => true;

    try {
      final response = await dio.get<dynamic>('/healthz');
      final status = response.statusCode ?? 0;
      final body = response.data;

      if (status == 200) {
        if (body is Map && body['status'] == 'ok') return;
        throw const ServerConfigException(
          'Server merespons, tetapi health check tidak valid.',
        );
      }
      if (status == 503 && body is Map && body['status'] == 'down') {
        throw const ServerConfigException(
          'Server berjalan, tetapi database belum siap.',
        );
      }
      if (status == 502 || status == 503 || status == 504 || status == 530) {
        throw const ServerConfigException(
          'Tunnel tidak dapat menjangkau server. Pastikan backend dan cloudflared berjalan.',
        );
      }
      if (status == 404) {
        throw const ServerConfigException(
          'Alamat tersebut tidak menjalankan API SmartPass.',
        );
      }
      if (status == 429) {
        throw const ServerConfigException(
          'Server sedang membatasi permintaan. Coba lagi sebentar.',
        );
      }
      throw ServerConfigException(
        'Server belum siap (status $status). Pastikan alamat sudah benar.',
      );
    } on DioException catch (error) {
      switch (error.type) {
        case DioExceptionType.badCertificate:
          throw const ServerConfigException(
            'Sertifikat HTTPS server tidak valid.',
          );
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
        case DioExceptionType.transformTimeout:
          throw const ServerConfigException(
            'Koneksi ke server terlalu lama. Periksa jaringan Anda.',
          );
        case DioExceptionType.cancel:
          throw const ServerConfigException('Pemeriksaan koneksi dibatalkan.');
        case DioExceptionType.connectionError:
        case DioExceptionType.badResponse:
        case DioExceptionType.unknown:
          throw const ServerConfigException(
            'Tidak dapat menjangkau server. Pastikan backend dan cloudflared berjalan.',
          );
      }
    }
  }
}
