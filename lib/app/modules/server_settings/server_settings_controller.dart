import 'package:get/get.dart';

import '../../core/config/env.dart';
import '../../core/config/server_url.dart';
import '../../core/network/dio_client.dart';
import '../../core/storage/secure_storage.dart';
import '../../core/storage/server_address_store.dart';
import '../../data/repositories/ticket_repository.dart';
import '../auth/auth_controller.dart';
import 'server_health_probe.dart';

typedef ApplyServerBaseUrl = void Function(String baseUrl);
typedef ClearLocalServerData = Future<void> Function();

/// Mengatur alamat backend aktif. Alamat kustom hanya diterima setelah
/// `/healthz` berhasil dan selalu HTTPS. Saat berganti server, sesi dan cache
/// tiket lama dibersihkan sebelum alamat baru dipakai.
class ServerSettingsController extends GetxController {
  ServerSettingsController({
    ServerAddressStore? store,
    ServerProbe? probe,
    String? defaultBaseUrl,
    ApplyServerBaseUrl? applyBaseUrl,
    ClearLocalServerData? clearLocalData,
  }) : _store = store ?? SecureServerAddressStore(),
       _probe = probe ?? _defaultProbe,
       _defaultBaseUrl = _withoutTrailingSlash(
         (defaultBaseUrl ?? Env.baseUrl).trim(),
       ),
       _applyBaseUrl = applyBaseUrl ?? _applyDioBaseUrl,
       _clearLocalData = clearLocalData ?? _defaultClearLocalData {
    baseUrl.value = _defaultBaseUrl;
  }

  final ServerAddressStore _store;
  final ServerProbe _probe;
  final String _defaultBaseUrl;
  final ApplyServerBaseUrl _applyBaseUrl;
  final ClearLocalServerData _clearLocalData;

  final RxString baseUrl = ''.obs;

  bool get isCustom => baseUrl.value != _defaultBaseUrl;

  String get defaultUrl => _defaultBaseUrl;

  String get currentHostLabel => serverHostLabel(baseUrl.value);

  /// Membaca alamat tersimpan sebelum sesi dipulihkan. Data rusak atau tidak
  /// valid diabaikan agar aplikasi tetap bisa dibuka dengan alamat bawaan.
  Future<void> load() async {
    String? saved;
    try {
      saved = await _store.read();
    } catch (_) {
      saved = null;
    }
    final candidate = saved == null ? null : normalizeServerBaseUrl(saved);
    final effective = candidate ?? _defaultBaseUrl;
    baseUrl.value = effective;
    _applyBaseUrl(effective);
  }

  String? validateAddress(String raw) {
    final text = raw.trim();
    if (text.isEmpty) return 'Alamat server wajib diisi.';
    if (_withoutTrailingSlash(text) == _defaultBaseUrl) return null;
    return serverBaseUrlError(raw);
  }

  Future<void> testConnection(String raw) async {
    final normalized = _requireAddress(raw);
    await _probe(normalized);
  }

  /// Mengembalikan `true` bila alamat aktif berubah. Alamat yang sama tidak
  /// menghapus sesi maupun cache.
  Future<bool> connect(String raw) async {
    final normalized = _requireAddress(raw);
    if (normalized == baseUrl.value) return false;

    await _probe(normalized);

    try {
      await _clearLocalData();
    } catch (_) {
      throw const ServerConfigException(
        'Data sesi lama tidak dapat dibersihkan. Coba lagi.',
      );
    }

    try {
      await _store.write(normalized);
    } catch (_) {
      throw const ServerConfigException(
        'Alamat server gagal disimpan. Coba lagi.',
      );
    }

    _applyBaseUrl(normalized);
    baseUrl.value = normalized;
    return true;
  }

  String _requireAddress(String raw) {
    final error = validateAddress(raw);
    if (error != null) throw ServerConfigException(error);
    final text = raw.trim();
    if (_withoutTrailingSlash(text) == _defaultBaseUrl) {
      return _defaultBaseUrl;
    }
    return normalizeServerBaseUrl(raw)!;
  }

  static String _withoutTrailingSlash(String value) {
    var result = value;
    while (result.endsWith('/')) {
      result = result.substring(0, result.length - 1);
    }
    return result;
  }

  static Future<void> _defaultProbe(String baseUrl) =>
      HttpServerProbe().check(baseUrl);

  static void _applyDioBaseUrl(String baseUrl) =>
      DioClient.instance.setBaseUrl(baseUrl);

  static Future<void> _defaultClearLocalData() async {
    if (Get.isRegistered<AuthController>()) {
      await Get.find<AuthController>().clearLocalSession();
    } else {
      await sharedSecureStorage.clear();
    }
    try {
      await TicketRepository().clearCache();
    } catch (_) {
      // Cache bersifat sementara; kegagalan menghapusnya tidak boleh
      // menggagalkan perpindahan server setelah sesi dihapus.
    }
  }
}
