import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:smartpass_mobile/app/core/storage/server_address_store.dart';
import 'package:smartpass_mobile/app/core/theme/app_theme.dart';
import 'package:smartpass_mobile/app/core/theme/theme_controller.dart';
import 'package:smartpass_mobile/app/data/repositories/auth_repository.dart';
import 'package:smartpass_mobile/app/modules/auth/auth_controller.dart';
import 'package:smartpass_mobile/app/modules/auth/login_view.dart';
import 'package:smartpass_mobile/app/modules/server_settings/server_settings_controller.dart';

import 'support/fakes.dart';

class _EmptyServerStore implements ServerAddressStore {
  @override
  Future<String?> read() async => null;

  @override
  Future<void> write(String value) async {}

  @override
  Future<void> clear() async {}
}

void usePhoneViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  setUp(() {
    Get.testMode = true;
    Get.put<ThemeController>(ThemeController());
    Get.put<AuthController>(
      AuthController(
        repository: AuthRepository(
          api: FakeApiProvider(),
          storage: FakeSessionStorage(),
        ),
      ),
    );
    Get.put<ServerSettingsController>(
      ServerSettingsController(
        store: _EmptyServerStore(),
        defaultBaseUrl: 'https://default.test',
        probe: (_) async {},
        applyBaseUrl: (_) {},
        clearLocalData: () async {},
      ),
    );
  });

  tearDown(Get.reset);

  testWidgets('shows the login form and demo accounts', (tester) async {
    usePhoneViewport(tester);
    await tester.pumpWidget(const GetMaterialApp(home: LoginView()));

    expect(find.text('Selamat datang\nkembali.'), findsOneWidget);
    expect(find.byKey(const Key('emailField')), findsOneWidget);
    expect(find.byKey(const Key('passwordField')), findsOneWidget);
    expect(find.text('Demo pembeli'), findsOneWidget);
    expect(find.text('Demo petugas'), findsOneWidget);
  });

  testWidgets('empty submit shows validation messages', (tester) async {
    usePhoneViewport(tester);
    await tester.pumpWidget(const GetMaterialApp(home: LoginView()));

    await tester.ensureVisible(find.byKey(const Key('loginButton')));
    await tester.tap(find.byKey(const Key('loginButton')));
    await tester.pump();

    expect(find.text('Email wajib diisi'), findsOneWidget);
    expect(find.text('Password wajib diisi'), findsOneWidget);
  });

  testWidgets('demo button fills the email and password', (tester) async {
    usePhoneViewport(tester);
    await tester.pumpWidget(const GetMaterialApp(home: LoginView()));

    final firstFill = find.text('Demo pembeli');
    await tester.ensureVisible(firstFill);
    await tester.tap(firstFill);
    await tester.pump();

    final email = tester.widget<TextFormField>(
      find.byKey(const Key('emailField')),
    );
    final password = tester.widget<TextFormField>(
      find.byKey(const Key('passwordField')),
    );
    expect(email.controller?.text, 'customer@smartpass.id');
    expect(password.controller?.text, 'password123');

    await tester.tap(find.text('Demo petugas'));
    await tester.pump();
    expect(email.controller?.text, 'officer@smartpass.id');
    expect(password.controller?.text, 'password123');
  });

  testWidgets('tombol Atur server membuka pengaturan alamat backend', (
    tester,
  ) async {
    usePhoneViewport(tester);
    await tester.pumpWidget(const GetMaterialApp(home: LoginView()));

    final button = find.byKey(const Key('serverSettingsButton'));
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();

    expect(find.text('Server SmartPass'), findsOneWidget);
    expect(find.byKey(const Key('serverUrlField')), findsOneWidget);
  });

  testWidgets('login remains usable on a short screen with keyboard', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.view.viewInsets = const FakeViewPadding(bottom: 270);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      GetMaterialApp(theme: AppTheme.dark, home: const LoginView()),
    );
    final demo = find.text('Demo petugas');
    await tester.ensureVisible(demo);
    await tester.tap(demo);
    await tester.pump();
    expect(find.text('officer@smartpass.id'), findsOneWidget);
  });
}
