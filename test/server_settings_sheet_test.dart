import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:smartpass_mobile/app/core/storage/server_address_store.dart';
import 'package:smartpass_mobile/app/core/theme/app_theme.dart';
import 'package:smartpass_mobile/app/core/theme/theme_controller.dart';
import 'package:smartpass_mobile/app/data/repositories/auth_repository.dart';
import 'package:smartpass_mobile/app/modules/auth/auth_controller.dart';
import 'package:smartpass_mobile/app/modules/server_settings/server_health_probe.dart';
import 'package:smartpass_mobile/app/modules/server_settings/server_settings_controller.dart';
import 'package:smartpass_mobile/app/modules/server_settings/server_settings_sheet.dart';
import 'package:smartpass_mobile/app/routes/app_routes.dart';

import 'support/fakes.dart';

const _defaultUrl = 'http://192.168.1.15:8000';
const _tunnelUrl = 'https://contoh-acak.trycloudflare.com';

class _FakeStore implements ServerAddressStore {
  String? stored;
  final writes = <String>[];

  @override
  Future<String?> read() async => stored;

  @override
  Future<void> write(String value) async {
    writes.add(value);
    stored = value;
  }

  @override
  Future<void> clear() async {
    stored = null;
  }
}

class _Env {
  _Env() : store = _FakeStore();

  final _FakeStore store;
  final probed = <String>[];
  final applied = <String>[];
  int clearCalls = 0;
  String? probeError;
  late ServerSettingsController settings;
}

Future<_Env> _setUp({String? savedUrl, bool loggedIn = false}) async {
  Get.testMode = true;
  final env = _Env();
  final storage = FakeSessionStorage();
  if (loggedIn) {
    storage
      ..storedToken = 'token-lama'
      ..storedUserId = 1
      ..storedRole = 'customer'
      ..storedName = 'Customer Demo'
      ..storedEmail = 'customer@smartpass.id';
  }
  Get.put<ThemeController>(ThemeController());
  Get.put<AuthController>(
    AuthController(
      repository: AuthRepository(api: FakeApiProvider(), storage: storage),
    ),
  );
  env.settings = Get.put<ServerSettingsController>(
    ServerSettingsController(
      store: env.store,
      defaultBaseUrl: _defaultUrl,
      probe: (url) async {
        env.probed.add(url);
        if (env.probeError != null) {
          throw ServerConfigException(env.probeError!);
        }
      },
      clearLocalData: () async {
        env.clearCalls++;
        if (Get.isRegistered<AuthController>()) {
          await Get.find<AuthController>().clearLocalSession();
        }
      },
      applyBaseUrl: env.applied.add,
    ),
  );
  if (savedUrl != null) {
    env.store.stored = savedUrl;
    await env.settings.load();
  }
  return env;
}

void _setView(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Widget _host({bool withLoginRoute = false}) {
  Widget page() => Scaffold(
    body: Builder(
      builder: (context) => Center(
        child: TextButton(
          key: const Key('openServer'),
          onPressed: () => showServerSettingsSheet(context),
          child: const Text('Buka'),
        ),
      ),
    ),
  );
  final app = GetMaterialApp(
    theme: AppTheme.light,
    home: withLoginRoute ? null : page(),
    initialRoute: withLoginRoute ? '/host' : null,
    getPages: withLoginRoute
        ? [
            GetPage(name: '/host', page: page),
            GetPage(
              name: AppRoutes.login,
              page: () => const Scaffold(
                body: Center(child: Text('Layar masuk tujuan')),
              ),
            ),
          ]
        : null,
  );
  return app;
}

Future<void> _openSheet(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('openServer')));
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Key key) async {
  final finder = find.byKey(key);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  tearDown(Get.reset);

  testWidgets('menampilkan alamat aktif, petunjuk, dan aksi', (tester) async {
    _setView(tester, const Size(390, 844));
    await _setUp();
    await tester.pumpWidget(_host());
    await _openSheet(tester);

    expect(find.text('Server SmartPass'), findsOneWidget);
    final field = tester.widget<TextFormField>(
      find.byKey(const Key('serverUrlField')),
    );
    expect(field.controller?.text, _defaultUrl);
    expect(find.text('Uji koneksi'), findsOneWidget);
    expect(find.text('Simpan & gunakan'), findsOneWidget);
    expect(find.textContaining('cloudflared'), findsWidgets);
  });

  testWidgets('uji koneksi menormalkan URL dan menampilkan berhasil', (
    tester,
  ) async {
    _setView(tester, const Size(390, 844));
    final env = await _setUp();
    await tester.pumpWidget(_host());
    await _openSheet(tester);

    await tester.enterText(
      find.byKey(const Key('serverUrlField')),
      '$_tunnelUrl/',
    );
    await _tap(tester, const Key('testServerButton'));

    expect(env.probed, [_tunnelUrl]);
    expect(find.text('Terhubung ke server.'), findsOneWidget);
    expect(env.clearCalls, 0);
    expect(env.store.writes, isEmpty);
    expect(env.applied, isEmpty);
  });

  testWidgets('menolak HTTP dan menampilkan pesan koneksi gagal', (
    tester,
  ) async {
    _setView(tester, const Size(390, 844));
    final env = await _setUp();
    await tester.pumpWidget(_host());
    await _openSheet(tester);

    await tester.enterText(
      find.byKey(const Key('serverUrlField')),
      'http://bukan-https.test',
    );
    await _tap(tester, const Key('testServerButton'));
    expect(env.probed, isEmpty);
    expect(find.textContaining('HTTPS lengkap'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('serverUrlField')), _tunnelUrl);
    env.probeError = 'Tunnel tidak dapat menjangkau server.';
    await _tap(tester, const Key('testServerButton'));
    expect(find.text('Tunnel tidak dapat menjangkau server.'), findsOneWidget);
  });

  testWidgets('simpan menguji, menghapus data lokal, lalu mengganti server', (
    tester,
  ) async {
    _setView(tester, const Size(390, 844));
    final env = await _setUp();
    await tester.pumpWidget(_host());
    await _openSheet(tester);

    await tester.enterText(find.byKey(const Key('serverUrlField')), _tunnelUrl);
    await _tap(tester, const Key('saveServerButton'));

    expect(env.probed, [_tunnelUrl]);
    expect(env.clearCalls, 1);
    expect(env.store.stored, _tunnelUrl);
    expect(env.applied, [_tunnelUrl]);
    expect(env.settings.baseUrl.value, _tunnelUrl);
    expect(find.text('Server SmartPass'), findsNothing);
    expect(find.text('Server berhasil diperbarui.'), findsOneWidget);
  });

  testWidgets('alamat bawaan dapat dipilih kembali', (tester) async {
    _setView(tester, const Size(390, 844));
    final env = await _setUp(savedUrl: _tunnelUrl);
    await tester.pumpWidget(_host());
    await _openSheet(tester);

    await _tap(tester, const Key('defaultServerButton'));
    final field = tester.widget<TextFormField>(
      find.byKey(const Key('serverUrlField')),
    );
    expect(field.controller?.text, _defaultUrl);

    await _tap(tester, const Key('saveServerButton'));
    expect(env.probed, [_defaultUrl]);
    expect(env.store.stored, _defaultUrl);
    expect(env.settings.baseUrl.value, _defaultUrl);
  });

  testWidgets('ganti server saat login membersihkan sesi dan ke layar masuk', (
    tester,
  ) async {
    _setView(tester, const Size(390, 844));
    final env = await _setUp(loggedIn: true);
    await tester.pumpWidget(_host(withLoginRoute: true));
    await tester.pumpAndSettle();
    expect(Get.find<AuthController>().isLoggedIn, isTrue);

    await _openSheet(tester);
    await tester.enterText(find.byKey(const Key('serverUrlField')), _tunnelUrl);
    await _tap(tester, const Key('saveServerButton'));

    expect(env.clearCalls, 1);
    expect(Get.find<AuthController>().isLoggedIn, isFalse);
    expect(find.text('Layar masuk tujuan'), findsOneWidget);
    expect(find.text('Server diubah. Silakan masuk kembali.'), findsOneWidget);
  });

  testWidgets('tetap dapat digunakan di layar sempit saat keyboard terbuka', (
    tester,
  ) async {
    _setView(tester, const Size(320, 568));
    tester.view.viewInsets = const FakeViewPadding(bottom: 230);
    await _setUp();
    await tester.pumpWidget(_host());
    await _openSheet(tester);

    await tester.enterText(find.byKey(const Key('serverUrlField')), _tunnelUrl);
    await _tap(tester, const Key('saveServerButton'));
    expect(tester.takeException(), isNull);
    expect(find.text('Server berhasil diperbarui.'), findsOneWidget);
  });
}
