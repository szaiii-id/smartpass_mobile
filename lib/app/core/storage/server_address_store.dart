import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Menyimpan alamat server pilihan pengguna di luar kunci sesi, sehingga
/// logout tidak menghapus alamat yang sudah diatur.
abstract class ServerAddressStore {
  Future<String?> read();
  Future<void> write(String value);
  Future<void> clear();
}

class SecureServerAddressStore implements ServerAddressStore {
  SecureServerAddressStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const _key = 'server_base_url';

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read() => _storage.read(key: _key);

  @override
  Future<void> write(String value) => _storage.write(key: _key, value: value);

  @override
  Future<void> clear() => _storage.delete(key: _key);
}
