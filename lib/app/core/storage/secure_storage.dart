import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Session contract, kept narrow so unit tests can use an in-memory fake
/// without touching platform channels.
abstract class SessionStorage {
  Future<void> saveSession({
    required String token,
    required int userId,
    required String role,
    required String name,
    required String email,
  });

  Future<String?> get token;
  Future<int?> get userId;
  Future<String?> get role;
  Future<String?> get userName;
  Future<String?> get userEmail;
  Future<void> clear();
}

class SecureStorage implements SessionStorage {
  SecureStorage({FlutterSecureStorage? storage})
    : _storage =
          storage ??
          const FlutterSecureStorage(
            aOptions: AndroidOptions(),
            iOptions: IOSOptions(
              accessibility: KeychainAccessibility.first_unlock,
            ),
          );

  static const _keyToken = 'access_token';
  static const _keyUserId = 'user_id';
  static const _keyRole = 'role';
  static const _keyName = 'user_name';
  static const _keyEmail = 'user_email';

  /// Keys owned by the session. Other entries in the same secure storage
  /// (e.g. the SQLCipher cache key) must survive a logout.
  static const _sessionKeys = [
    _keyToken,
    _keyUserId,
    _keyRole,
    _keyName,
    _keyEmail,
  ];

  final FlutterSecureStorage _storage;

  @override
  Future<void> saveSession({
    required String token,
    required int userId,
    required String role,
    required String name,
    required String email,
  }) async {
    await Future.wait([
      _storage.write(key: _keyToken, value: token),
      _storage.write(key: _keyUserId, value: userId.toString()),
      _storage.write(key: _keyRole, value: role),
      _storage.write(key: _keyName, value: name),
      _storage.write(key: _keyEmail, value: email),
    ]);
  }

  @override
  Future<String?> get token => _storage.read(key: _keyToken);

  @override
  Future<int?> get userId async {
    final raw = await _storage.read(key: _keyUserId);
    return int.tryParse(raw ?? '');
  }

  @override
  Future<String?> get role => _storage.read(key: _keyRole);

  @override
  Future<String?> get userName => _storage.read(key: _keyName);

  @override
  Future<String?> get userEmail => _storage.read(key: _keyEmail);

  @override
  Future<void> clear() async {
    // Deliberately not deleteAll(): that would also wipe the offline cache
    // key, silently destroying the encrypted ticket database on logout.
    await Future.wait(_sessionKeys.map((key) => _storage.delete(key: key)));
  }
}
