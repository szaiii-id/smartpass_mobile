import 'dart:async';

import '../../core/storage/secure_storage.dart';
import '../models/user_model.dart';
import '../providers/api_provider.dart';

class AuthRepository {
  AuthRepository({ApiProvider? api, SessionStorage? storage})
    : _api = api ?? HttpApiProvider(),
      _storage = storage ?? sharedSecureStorage;

  final ApiProvider _api;
  final SessionStorage _storage;

  Future<UserModel> login(String email, String password) async {
    final result = await _api.login(email, password);
    await _storage.saveSession(
      token: result.token,
      userId: result.user.id,
      role: result.user.role,
      name: result.user.name,
      email: result.user.email,
    );
    return result.user;
  }

  /// Restores the session from the encrypted store. A token without a role or
  /// user id is treated as corrupt and cleared instead of producing a broken
  /// half-authenticated state.
  Future<UserModel?> restoreSession() async {
    final token = await _storage.token;
    if (token == null || token.isEmpty) return null;

    final userId = await _storage.userId;
    final role = await _storage.role;
    final name = await _storage.userName;
    final email = await _storage.userEmail;
    if (userId == null || role == null || role.isEmpty) {
      await _storage.clear();
      return null;
    }

    return UserModel(
      id: userId,
      name: name ?? '',
      email: email ?? '',
      role: role,
    );
  }

  Future<void> logout() async {
    String? token;
    try {
      token = await _storage.token;
    } catch (_) {
      token = null;
    }
    // Clear local state first so logout never waits on a slow/unreachable
    // backend. Server-side token revocation remains best effort in background.
    await _storage.clear();
    if (token != null && token.isNotEmpty) {
      unawaited(_revokeToken(token));
    }
  }

  Future<void> _revokeToken(String token) async {
    try {
      final api = _api;
      if (api is TokenLogoutProvider) {
        await (api as TokenLogoutProvider).logoutWithToken(token);
      } else {
        await api.logout();
      }
    } catch (_) {
      // Best effort: local logout must still succeed when offline.
    }
  }

  /// Menghapus sesi lokal tanpa memanggil server lama, dipakai saat alamat
  /// server diganti agar token lama tidak terbawa ke server berikutnya.
  Future<void> clearLocalSession() => _storage.clear();
}
