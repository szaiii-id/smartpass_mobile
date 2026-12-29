import 'package:get/get.dart';

import '../../core/network/api_exception.dart';
import '../../core/network/session_events.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository.dart';
import '../../routes/app_routes.dart';

class AuthController extends GetxController {
  AuthController({AuthRepository? repository})
    : repository = repository ?? AuthRepository();

  final AuthRepository repository;

  final isInitialized = false.obs;
  final isLoading = false.obs;
  final user = Rxn<UserModel>();
  final errorMessage = RxnString();

  bool get isLoggedIn => user.value != null;
  bool get isOfficer => user.value?.role == 'officer';
  bool get isCustomer => user.value?.role == 'customer';
  String get displayName => user.value?.name ?? '';

  @override
  void onInit() {
    super.onInit();
    SessionEvents.onUnauthorized = _handleUnauthorized;
    _restoreSession();
  }

  void _handleUnauthorized() {
    user.value = null;
    errorMessage.value = 'Sesi Anda berakhir. Silakan masuk kembali.';
  }

  Future<void> _restoreSession() async {
    try {
      user.value = await repository.restoreSession();
    } catch (_) {
      user.value = null;
    } finally {
      isInitialized.value = true;
    }
  }

  Future<bool> login(String email, String password) async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final loggedIn = await repository.login(email, password);
      if (!loggedIn.isCustomer && !loggedIn.isOfficer) {
        await repository.logout();
        errorMessage.value =
            'Akun admin hanya dapat digunakan di panel web SmartPass.';
        return false;
      }
      user.value = loggedIn;
      routeAfterLogin(loggedIn);
      return true;
    } on ApiException catch (error) {
      errorMessage.value = error.message;
      return false;
    } catch (_) {
      errorMessage.value = 'Terjadi kesalahan. Silakan coba lagi.';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    isLoading.value = true;
    try {
      await repository.logout();
    } finally {
      user.value = null;
      isLoading.value = false;
      goToLogin();
    }
  }

  Future<void> clearLocalSession() async {
    await repository.clearLocalSession();
    user.value = null;
    errorMessage.value = null;
  }

  /// Navigation seams are methods so unit tests can override them without
  /// booting a full GetMaterialApp.
  void routeAfterLogin(UserModel loggedIn) {
    Get.offAllNamed(
      loggedIn.isOfficer ? AppRoutes.officerScanner : AppRoutes.customerHome,
    );
  }

  void goToLogin() => Get.offAllNamed(AppRoutes.login);
}
