import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:smartpass_mobile/app/core/theme/app_theme.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:smartpass_mobile/app/core/network/api_exception.dart';
import 'package:smartpass_mobile/app/data/models/event_model.dart';
import 'package:smartpass_mobile/app/data/models/ticket_model.dart';
import 'package:smartpass_mobile/app/data/providers/local_ticket_provider.dart';
import 'package:smartpass_mobile/app/data/repositories/auth_repository.dart';
import 'package:smartpass_mobile/app/data/repositories/ticket_repository.dart';
import 'package:smartpass_mobile/app/core/theme/theme_controller.dart';
import 'package:smartpass_mobile/app/modules/auth/auth_controller.dart';
import 'package:smartpass_mobile/app/modules/my_tickets/my_tickets_controller.dart';
import 'package:smartpass_mobile/app/modules/my_tickets/my_tickets_view.dart';

import 'support/fakes.dart';

class _FakeLocalTicketProvider extends LocalTicketProvider {
  List<TicketModel> stored = const [];

  @override
  Future<List<TicketModel>> getTickets(int userId) async => stored;

  @override
  Future<void> replaceTickets(int userId, List<TicketModel> tickets) async {
    stored = tickets;
  }

  @override
  Future<void> clearAll() async {
    stored = const [];
  }
}

class _TicketActions extends MyTicketsController {
  _TicketActions({required super.repository});
  TicketModel? printed;
  TicketModel? shared;
  @override
  Future<void> printPdf(TicketModel ticket) async {
    printed = ticket;
  }

  @override
  Future<void> sharePdf(TicketModel ticket) async {
    shared = ticket;
  }
}

EventModel _event(int id, String title) => EventModel(
  id: id,
  title: title,
  eventDate: DateTime(2026, 12, 21, 19),
  location: 'Jakarta Convention Center',
  price: 150000,
  quota: 100,
  quotaRemaining: 80,
);

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID', null);
  });

  setUp(() {
    Get.testMode = true;
    Get.put<ThemeController>(ThemeController());
  });

  tearDown(Get.reset);

  testWidgets('tiket saya memisahkan tab aktif/riwayat dan membuka detail', (
    tester,
  ) async {
    final auth = AuthController(
      repository: AuthRepository(
        api: FakeApiProvider(),
        storage: FakeSessionStorage(),
      ),
    )..user.value = demoCustomer();
    Get.put<AuthController>(auth);

    final api = FakeApiProvider()
      ..tickets = [
        TicketModel(
          id: 1,
          ticketCode: '550e8400-e29b-41d4-a716-446655440000',
          status: 'paid',
          usedAt: null,
          event: _event(1, 'Konser Musik Nusantara'),
        ),
        TicketModel(
          id: 2,
          ticketCode: '550e8400-e29b-41d4-a716-446655440001',
          status: 'used',
          usedAt: DateTime(2026, 12, 20),
          event: _event(2, 'Festival Kuliner Bandung'),
        ),
      ];
    final controller = _TicketActions(
      repository: TicketRepository(api: api, local: _FakeLocalTicketProvider()),
    );
    Get.put<MyTicketsController>(controller);

    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      GetMaterialApp(theme: AppTheme.dark, home: const MyTicketsView()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tiket Saya'), findsWidgets);
    expect(find.text('Aktif'), findsWidgets);
    expect(find.text('Konser Musik Nusantara'), findsOneWidget);
    expect(find.text('Festival Kuliner Bandung'), findsNothing);

    await tester.tap(find.text('Riwayat'));
    await tester.pumpAndSettle();
    expect(find.text('Festival Kuliner Bandung'), findsOneWidget);
    expect(find.text('Konser Musik Nusantara'), findsNothing);

    await tester.tap(find.text('Lihat detail'));
    await tester.pumpAndSettle();
    expect(find.text('E-TICKET'), findsOneWidget);
    expect(find.text('Bagikan PDF'), findsOneWidget);
    await tester.tap(find.text('Cetak / simpan'));
    await tester.tap(find.text('Bagikan PDF'));
    expect(controller.printed?.id, 2);
    expect(controller.shared?.id, 2);
  });

  testWidgets('offline mode shows the banner, cached tickets and local QR', (
    tester,
  ) async {
    final auth = AuthController(
      repository: AuthRepository(
        api: FakeApiProvider(),
        storage: FakeSessionStorage(),
      ),
    )..user.value = demoCustomer();
    Get.put<AuthController>(auth);

    final api = FakeApiProvider()
      ..ticketsError = ApiException(
        'Tidak dapat terhubung ke server. Pastikan backend berjalan.',
      );
    final local = _FakeLocalTicketProvider()
      ..stored = [
        TicketModel(
          id: 9,
          ticketCode: '550e8400-e29b-41d4-a716-446655440009',
          status: 'paid',
          usedAt: null,
          event: _event(1, 'Konser Musik Nusantara'),
        ),
      ];
    final controller = MyTicketsController(
      repository: TicketRepository(api: api, local: local),
    );
    Get.put<MyTicketsController>(controller);

    await tester.pumpWidget(const GetMaterialApp(home: MyTicketsView()));
    await tester.pumpAndSettle();

    expect(
      find.text('Mode offline — menampilkan tiket tersimpan'),
      findsOneWidget,
    );
    expect(find.text('Konser Musik Nusantara'), findsOneWidget);

    await tester.tap(find.text('Konser Musik Nusantara'));
    await tester.pumpAndSettle();

    expect(find.byType(QrImageView), findsOneWidget);
    expect(find.text('550e8400-e29b-41d4-a716-446655440009'), findsOneWidget);
  });
}
