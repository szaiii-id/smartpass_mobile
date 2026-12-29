import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:smartpass_mobile/app/core/theme/app_theme.dart';
import 'package:smartpass_mobile/app/data/models/event_model.dart';
import 'package:smartpass_mobile/app/data/repositories/auth_repository.dart';
import 'package:smartpass_mobile/app/data/repositories/event_repository.dart';
import 'package:smartpass_mobile/app/modules/auth/auth_controller.dart';
import 'package:smartpass_mobile/app/modules/customer_home/home_controller.dart';
import 'package:smartpass_mobile/app/modules/customer_home/home_view.dart';
import 'package:smartpass_mobile/app/core/theme/theme_controller.dart';

import 'support/fakes.dart';

class _FakeEventRepository extends EventRepository {
  _FakeEventRepository(this.result) : super(api: FakeApiProvider());

  final List<EventModel> result;

  @override
  Future<List<EventModel>> getEvents({String? search}) async => result;
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID', null);
  });

  setUp(() {
    Get.testMode = true;
    Get.put<ThemeController>(ThemeController());
  });

  tearDown(Get.reset);

  testWidgets('home renders event cards and empty/error-safe layout', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final events = [
      EventModel(
        id: 1,
        title: 'Konser Musik Nusantara',
        eventDate: DateTime(2026, 12, 20, 19),
        location: 'Banjarmasin',
        price: 150000,
        quota: 100,
        quotaRemaining: 10,
      ),
      EventModel(
        id: 2,
        title: 'Festival Kuliner Banjar',
        eventDate: DateTime(2027, 1, 10, 16),
        location: 'Taman Kamboja',
        price: 25000,
        quota: 150,
        quotaRemaining: 0,
      ),
    ];

    final storage = FakeSessionStorage()
      ..storedToken = 'token'
      ..storedUserId = 1
      ..storedRole = 'customer'
      ..storedName = 'Customer Demo'
      ..storedEmail = 'customer@smartpass.id';
    final auth = AuthController(
      repository: AuthRepository(api: FakeApiProvider(), storage: storage),
    );
    Get.put<AuthController>(auth);

    final controller = HomeController(repository: _FakeEventRepository(events));
    Get.put<HomeController>(controller);

    await tester.pumpWidget(
      GetMaterialApp(theme: AppTheme.light, home: const HomeView()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Konser Musik Nusantara'), findsOneWidget);
    expect(find.text('Festival Kuliner Banjar'), findsOneWidget);
    expect(find.text('Sisa 10'), findsOneWidget);
    expect(find.text('Habis'), findsOneWidget);
    expect(find.text('Halo, Customer Demo'), findsOneWidget);
    expect(find.textContaining('150.000'), findsOneWidget);
    expect(find.text('Jelajah Acara'), findsOneWidget);
    expect(find.text('Beranda'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('searchField')), 'Banjar');
    tester.view.viewInsets = const FakeViewPadding(bottom: 900);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isTrue);
    await tester.tap(find.byTooltip('Hapus pencarian'));
    await tester.pump(const Duration(milliseconds: 450));
    expect(controller.query.value, isEmpty);
    tester.view.resetViewInsets();
    tester.view.physicalSize = const Size(960, 1800);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
