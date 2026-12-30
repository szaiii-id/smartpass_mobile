import 'dart:async';
import 'dart:convert';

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

/// Single app-wide secure storage instance so the session decoded during
/// startup (and written during login) is shared with the API interceptor
/// instead of hitting the platform keystore again for every request.
final SecureStorage sharedSecureStorage = SecureStorage();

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

  /// New single-entry session record. Keeping the five fields in one value
  /// turns session restore into one `readAll` call and login into one write
  /// instead of five platform-channel round trips.
  static const _keySession = 'session';

  /// Legacy keys still removed on logout so an upgraded install cannot leave
  /// an old session behind.
  static const _legacySessionKeys = [
    _keyToken,
    _keyUserId,
    _keyRole,
    _keyName,
    _keyEmail,
  ];

  /// Keys owned by the session. Other entries in the same secure storage
  /// (e.g. the SQLCipher cache key) must survive a logout.
  static const _sessionKeys = [_keySession, ..._legacySessionKeys];

  final FlutterSecureStorage _storage;

  bool _cacheLoaded = false;
  Future<void>? _cacheLoad;
  String? _token;
  int? _userId;
  String? _role;
  String? _name;
  String? _email;

  Future<void> _ensureLoaded() {
    if (_cacheLoaded) return Future.value();
    final pending = _cacheLoad;
    if (pending != null) return pending;
    final load = _loadFromStorage();
    _cacheLoad = load;
    return load.whenComplete(() => _cacheLoad = null);
  }

  Future<void> _loadFromStorage() async {
    // One platform round trip reads the whole session, including installs
    // upgraded from the old five-key layout.
    final all = await _storage.readAll();
    final rawSession = all[_keySession];
    if (rawSession != null && rawSession.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawSession);
        if (decoded is Map) {
          _token = decoded['token']?.toString();
          _userId = int.tryParse(decoded['user_id']?.toString() ?? '');
          _role = decoded['role']?.toString();
          _name = decoded['name']?.toString();
          _email = decoded['email']?.toString();
          _cacheLoaded = true;
          return;
        }
      } on FormatException {
        // Fall through to the legacy keys/empty state below.
      }
    }

    _token = all[_keyToken];
    _userId = int.tryParse(all[_keyUserId] ?? '');
    _role = all[_keyRole];
    _name = all[_keyName];
    _email = all[_keyEmail];
    _cacheLoaded = true;
  }

  @override
  Future<void> saveSession({
    required String token,
    required int userId,
    required String role,
    required String name,
    required String email,
  }) async {
    final encoded = jsonEncode({
      'token': token,
      'user_id': userId,
      'role': role,
      'name': name,
      'email': email,
    });
    await _storage.write(key: _keySession, value: encoded);
    _token = token;
    _userId = userId;
    _role = role;
    _name = name;
    _email = email;
    _cacheLoaded = true;
  }

  @override
  Future<String?> get token async {
    await _ensureLoaded();
    return _token;
  }

  @override
  Future<int?> get userId async {
    await _ensureLoaded();
    return _userId;
  }

  @override
  Future<String?> get role async {
    await _ensureLoaded();
    return _role;
  }

  @override
  Future<String?> get userName async {
    await _ensureLoaded();
    return _name;
  }

  @override
  Future<String?> get userEmail async {
    await _ensureLoaded();
    return _email;
  }

  @override
  Future<void> clear() async {
    // Deliberately not deleteAll(): that would also wipe the offline cache
    // key, silently destroying the encrypted ticket database on logout.
    try {
      await Future.wait(_sessionKeys.map((key) => _storage.delete(key: key)));
    } finally {
      _token = null;
      _userId = null;
      _role = null;
      _name = null;
      _email = null;
      _cacheLoaded = true;
    }
  }
}
