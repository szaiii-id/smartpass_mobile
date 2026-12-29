import '../../core/storage/secure_storage.dart';
import '../models/user_model.dart';
import '../providers/api_provider.dart';

class AuthRepository {
  AuthRepository({ApiProvider? api, SessionStorage? storage})
    : _api = api ?? HttpApiProvider(),
      _storage = storage ?? SecureStorage();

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
    try {
      await _api.logout();
    } catch (_) {
      // Best effort: local logout must still succeed when offline.
    } finally {
      await _storage.clear();
    }
  }

  /// Menghapus sesi lokal tanpa memanggil server lama, dipakai saat alamat
  /// server diganti agar token lama tidak terbawa ke server berikutnya.
  Future<void> clearLocalSession() => _storage.clear();
}
