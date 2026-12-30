import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:smartpass_mobile/app/core/theme/app_theme.dart';
import 'package:smartpass_mobile/app/data/repositories/auth_repository.dart';
import 'package:smartpass_mobile/app/modules/auth/auth_controller.dart';
import 'package:smartpass_mobile/app/modules/auth/splash_view.dart';
import 'package:smartpass_mobile/app/routes/app_routes.dart';

import 'support/fakes.dart';

class _PendingSession extends FakeSessionStorage {
  final result = Completer<String?>();

  @override
  Future<String?> get token => result.future;
}

Future<void> showSplash(
  WidgetTester tester,
  FakeSessionStorage storage, {
  bool dark = false,
  bool reduceMotion = false,
  Size size = const Size(390, 844),
  double textScale = 1,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  Get.put(
    AuthController(
      repository: AuthRepository(api: FakeApiProvider(), storage: storage),
    ),
    permanent: true,
  );
  await tester.pumpWidget(
    GetMaterialApp(
      theme: dark ? AppTheme.dark : AppTheme.light,
      initialRoute: AppRoutes.splash,
      getPages: [
        GetPage(
          name: AppRoutes.splash,
          page: () => MediaQuery(
            data: MediaQueryData(
              size: size,
              disableAnimations: reduceMotion,
              textScaler: TextScaler.linear(textScale),
            ),
            child: const SplashView(),
          ),
        ),
        for (final route in [
          AppRoutes.login,
          AppRoutes.customerHome,
          AppRoutes.officerScanner,
        ])
          GetPage(name: route, page: () => Text(route)),
      ],
    ),
  );
}

void main() {
  setUp(() => Get.testMode = true);
  tearDown(Get.reset);

  testWidgets('a fast session still shows the moving ticket before login', (
    tester,
  ) async {
    await showSplash(tester, FakeSessionStorage());
    final ticket = find.image(const AssetImage('assets/splash/ticket.png'));
    final start = tester.getCenter(ticket);
    await tester.pump(const Duration(milliseconds: 250));
    expect(tester.getCenter(ticket).dy, lessThan(start.dy));
    expect(find.text(AppRoutes.login), findsNothing);
    // Render the first frame past the 600 ms animation boundary.
    await tester.pump(const Duration(milliseconds: 366));
    await tester.pump();
    expect(find.text(AppRoutes.login), findsOneWidget);
  });

  testWidgets('disposing during the intro does not trigger navigation', (
    tester,
  ) async {
    await showSplash(tester, FakeSessionStorage());
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('night scene waits for the officer session even after a tap', (
    tester,
  ) async {
    final session = _PendingSession()
      ..storedRole = 'officer'
      ..storedUserId = 2;
    await showSplash(tester, session, dark: true);
    await tester.tapAt(const Offset(20, 60));
    await tester.pumpAndSettle();
    expect(
      find.image(const AssetImage('assets/splash/night.png')),
      findsOneWidget,
    );
    expect(find.text('SmartPass'), findsOneWidget);
    session.result.complete('test-token');
    await tester.pumpAndSettle();
    expect(find.text(AppRoutes.officerScanner), findsOneWidget);
  });

  testWidgets('tap skips the intro once customer data is ready', (
    tester,
  ) async {
    final storage = FakeSessionStorage()
      ..storedRole = 'customer'
      ..storedUserId = 1
      ..storedToken = 'test-token';
    await showSplash(tester, storage);
    await tester.pump();
    expect(find.text(AppRoutes.customerHome), findsNothing);
    await tester.tapAt(const Offset(100, 100));
    await tester.pump(); // Flush ticker cancellation.
    await tester.pump();
    expect(find.text(AppRoutes.customerHome), findsOneWidget);
  });

  testWidgets('reduced motion opens the destination without waiting', (
    tester,
  ) async {
    await showSplash(tester, FakeSessionStorage(), reduceMotion: true);
    await tester.pump(); // Flush ticker cancellation and session restoration.
    await tester.pump();
    expect(find.text(AppRoutes.login), findsOneWidget);
  });

  for (final size in [const Size(320, 568), const Size(640, 320)]) {
    testWidgets('day scene fits large text at $size', (tester) async {
      final storage = _PendingSession();
      await showSplash(tester, storage, size: size, textScale: 2);
      await tester.pumpAndSettle();
      expect(
        find.image(const AssetImage('assets/splash/day.png')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      final caption = tester.getRect(find.textContaining('Tiket acara'));
      expect(caption.bottom, lessThan(size.height));
      expect(caption.left, greaterThanOrEqualTo(0));
      expect(caption.right, lessThanOrEqualTo(size.width));
      storage.result.complete(null);
      await tester.pumpAndSettle();
      expect(find.text(AppRoutes.login), findsOneWidget);
    });
  }
}
