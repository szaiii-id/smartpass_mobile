import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart' hide Response;

import '../../routes/app_routes.dart';
import '../config/env.dart';
import '../storage/secure_storage.dart';
import 'session_events.dart';

/// Single configured Dio instance for the whole application:
/// - attaches the bearer token automatically,
/// - clears the session and returns to login on 401 (except during login),
/// - logs only method/path/status in debug builds (never headers or bodies).
class DioClient {
  DioClient._();

  static final DioClient instance = DioClient._();

  late final Dio dio = _buildDio();

  final _storage = sharedSecureStorage;
  bool _handlingUnauthorized = false;
  bool _pinningApplied = false;

  String get baseUrl => dio.options.baseUrl;

  /// Mengganti alamat backend saat aplikasi berjalan. Pinning hanya berlaku
  /// untuk host HTTPS bawaan; alamat kustom tetap memakai validasi TLS sistem.
  void setBaseUrl(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(
        value,
        'value',
        'Alamat server tidak boleh kosong.',
      );
    }
    dio.options.baseUrl = trimmed;
    _configureCertificatePinning(dio, trimmed);
  }

  Dio _buildDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: Env.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 30),
        headers: const {'Accept': 'application/json'},
      ),
    );
    _configureCertificatePinning(dio, Env.baseUrl);

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _storage.token;
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          final path = error.requestOptions.path;
          final isAuthEndpoint =
              path.contains('/login') || path.contains('/logout');
          if (error.response?.statusCode == 401 && !isAuthEndpoint) {
            await _handleUnauthorized();
          }
          handler.next(error);
        },
      ),
    );

    if (kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(
          request: true,
          requestHeader: false,
          requestBody: false,
          responseHeader: false,
          responseBody: false,
          error: true,
          logPrint: (message) => debugPrint('[API] $message'),
        ),
      );
    }

    return dio;
  }

  /// Enforces a leaf-certificate pin when [Env.certPinSha256] is set and the
  /// API uses HTTPS.
  ///
  /// The pin is checked inside `badCertificateCallback` during the TLS
  /// handshake, with all system roots discarded. That means the pinned
  /// certificate is the only trust anchor and the check runs *before* the
  /// request (and its bearer token) is sent. A plain CA-validated connection
  /// with a different certificate is rejected at handshake time.
  ///
  /// Multiple comma-separated pins are supported so a backup pin can be
  /// shipped before rotating the certificate. Compute a pin with:
  ///
  /// ```sh
  /// openssl s_client -connect host:443 </dev/null 2>/dev/null |
  ///   openssl x509 -noout -fingerprint -sha256
  /// ```
  void _configureCertificatePinning(Dio dio, String baseUrl) {
    final pins = parseCertificatePins(Env.certPinSha256);
    if (!shouldPinServer(
      baseUrl: baseUrl,
      pinnedBaseUrl: Env.baseUrl,
      pins: pins,
    )) {
      if (_pinningApplied) {
        dio.httpClientAdapter = IOHttpClientAdapter();
        _pinningApplied = false;
      }
      return;
    }

    dio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () {
        // Trust nothing by default: the pin is the only trust anchor.
        final client = HttpClient(
          context: SecurityContext(withTrustedRoots: false),
        );
        client.badCertificateCallback = (certificate, host, port) {
          final now = DateTime.now();
          if (now.isBefore(certificate.startValidity) ||
              now.isAfter(certificate.endValidity)) {
            return false;
          }
          final fingerprint = sha256.convert(certificate.der).toString();
          return pins.contains(fingerprint);
        };
        return client;
      },
    );
    _pinningApplied = true;
  }

  Future<void> _handleUnauthorized() async {
    if (_handlingUnauthorized) return;
    _handlingUnauthorized = true;
    try {
      await _storage.clear();
      SessionEvents.notifyUnauthorized();
      if (Get.currentRoute != AppRoutes.login) {
        Get.offAllNamed(AppRoutes.login);
      }
    } finally {
      _handlingUnauthorized = false;
    }
  }
}

/// Pinning hanya untuk origin HTTPS bawaan yang dikonfigurasi saat build.
/// Host kustom (misalnya Quick Tunnel) memakai trust store sistem.
bool shouldPinServer({
  required String baseUrl,
  required String pinnedBaseUrl,
  required Set<String> pins,
}) {
  if (pins.isEmpty) return false;
  final target = Uri.tryParse(baseUrl);
  final pinned = Uri.tryParse(pinnedBaseUrl);
  if (target == null || pinned == null || target.host.isEmpty) return false;
  return target.scheme == 'https' &&
      pinned.scheme == 'https' &&
      target.host.toLowerCase() == pinned.host.toLowerCase() &&
      target.port == pinned.port;
}

/// Normalizes a comma-separated list of SHA-256 certificate fingerprints:
/// hex, colons optional, case-insensitive. Empty entries are dropped.
Set<String> parseCertificatePins(String raw) {
  return raw
      .split(',')
      .map((pin) => pin.replaceAll(':', '').trim().toLowerCase())
      .where((pin) => pin.isNotEmpty)
      .toSet();
}
