import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:smartpass_mobile/app/core/network/api_exception.dart';
import 'package:smartpass_mobile/app/data/models/api_results.dart';
import 'package:smartpass_mobile/app/data/models/user_model.dart';
import 'package:smartpass_mobile/app/data/repositories/auth_repository.dart';
import 'package:smartpass_mobile/app/modules/auth/auth_controller.dart';

import 'support/fakes.dart';

class _TestAuthController extends AuthController {
  _TestAuthController({required super.repository});

  UserModel? routedUser;
  bool wentToLogin = false;

  @override
  void routeAfterLogin(UserModel loggedIn) {
    routedUser = loggedIn;
  }

  @override
  void goToLogin() {
    wentToLogin = true;
  }
}

void main() {
  setUp(() {
    Get.testMode = true;
  });

  tearDown(Get.reset);

  test('login saves the session and routes by role', () async {
    final storage = FakeSessionStorage();
    final api = FakeApiProvider()
      ..loginResult = LoginResult(token: 'token-abc', user: demoCustomer());
    final controller = _TestAuthController(
      repository: AuthRepository(api: api, storage: storage),
    );

    final ok = await controller.login('customer@smartpass.id', 'password123');

    expect(ok, isTrue);
    expect(controller.isLoggedIn, isTrue);
    expect(controller.user.value?.role, 'customer');
    expect(controller.routedUser?.id, 1);
    expect(storage.storedToken, 'token-abc');
    expect(storage.storedUserId, 1);
    expect(storage.storedRole, 'customer');
  });

  test(
    'wrong password keeps the user logged out and exposes the message',
    () async {
      final api = FakeApiProvider()
        ..loginError = ApiException(
          'Email atau password salah',
          statusCode: 401,
        );
      final controller = _TestAuthController(
        repository: AuthRepository(api: api, storage: FakeSessionStorage()),
      );

      final ok = await controller.login('customer@smartpass.id', 'wrong');

      expect(ok, isFalse);
      expect(controller.isLoggedIn, isFalse);
      expect(controller.errorMessage.value, 'Email atau password salah');
      expect(controller.routedUser, isNull);
    },
  );

  test('officer login routes to the officer flow', () async {
    final api = FakeApiProvider()
      ..loginResult = LoginResult(token: 'officer-token', user: demoOfficer());
    final controller = _TestAuthController(
      repository: AuthRepository(api: api, storage: FakeSessionStorage()),
    );

    await controller.login('officer@smartpass.id', 'password123');

    expect(controller.routedUser?.role, 'officer');
  });

  test('admin login is rejected on mobile without looping routes', () async {
    final storage = FakeSessionStorage();
    final api = FakeApiProvider()
      ..loginResult = LoginResult(token: 'admin-token', user: demoAdmin());
    final controller = _TestAuthController(
      repository: AuthRepository(api: api, storage: storage),
    );

    final ok = await controller.login('admin@smartpass.id', 'admin123');

    expect(ok, isFalse);
    expect(controller.isLoggedIn, isFalse);
    expect(controller.errorMessage.value, contains('panel web'));
    expect(api.logoutCalls, 1);
    expect(storage.storedToken, isNull);
  });

  test('logout clears the session even when the API call fails', () async {
    final storage = FakeSessionStorage()
      ..storedToken = 'token'
      ..storedUserId = 1
      ..storedRole = 'customer';
    final api = _FailingLogoutApi();
    final controller = _TestAuthController(
      repository: AuthRepository(api: api, storage: storage),
    );

    await controller.logout();

    expect(controller.isLoggedIn, isFalse);
    expect(controller.wentToLogin, isTrue);
    expect(storage.storedToken, isNull);
  });

  test('clearLocalSession menghapus sesi tanpa memanggil API logout', () async {
    final storage = FakeSessionStorage()
      ..storedToken = 'token'
      ..storedUserId = 1
      ..storedRole = 'customer';
    final api = FakeApiProvider()
      ..loginResult = LoginResult(token: 'token', user: demoCustomer());
    final controller = _TestAuthController(
      repository: AuthRepository(api: api, storage: storage),
    );
    await controller.login('customer@smartpass.id', 'password123');
    expect(controller.isLoggedIn, isTrue);

    await controller.clearLocalSession();

    expect(controller.isLoggedIn, isFalse);
    expect(storage.storedToken, isNull);
    expect(api.logoutCalls, 0);
    expect(controller.wentToLogin, isFalse);
  });
}

class _FailingLogoutApi extends FakeApiProvider {
  @override
  Future<void> logout() async {
    throw ApiException('offline');
  }
}
