import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:smartpass_mobile/app/core/network/api_exception.dart';
import 'package:smartpass_mobile/app/core/theme/app_theme.dart';
import 'package:smartpass_mobile/app/data/models/event_model.dart';
import 'package:smartpass_mobile/app/data/models/order_model.dart';
import 'package:smartpass_mobile/app/data/repositories/order_repository.dart';
import 'package:smartpass_mobile/app/modules/order/order_controller.dart';
import 'package:smartpass_mobile/app/modules/order/order_view.dart';

import 'support/fakes.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID', null);
  });

  setUp(() {
    Get.testMode = true;
  });

  tearDown(Get.reset);

  testWidgets(
    'checkout changes quantity and waits for proof on a narrow screen',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final api = FakeApiProvider()
        ..createdOrder = const OrderModel(
          orderId: 23,
          quantity: 2,
          totalAmount: 300000,
          status: 'pending',
        );
      final controller = OrderController(repository: OrderRepository(api: api))
        ..event = EventModel(
          id: 1,
          title: 'Konser Musik Nusantara',
          eventDate: DateTime(2027, 1, 12),
          location: 'Banjarmasin',
          price: 150000,
          quota: 200,
          quotaRemaining: 150,
        );
      Get.put<OrderController>(controller);
      await tester.pumpWidget(
        GetMaterialApp(theme: AppTheme.dark, home: const OrderView()),
      );
      await tester.tap(find.byIcon(Icons.add_rounded));
      await tester.pump();
      expect(find.textContaining('300.000'), findsWidgets);
      await tester.tap(find.byKey(const Key('createOrderButton')));
      await tester.pumpAndSettle();
      expect(find.text('Unggah bukti transfer'), findsOneWidget);
      expect(find.textContaining('300.000'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('payButton')))
            .onPressed,
        isNull,
      );
    },
  );

  testWidgets('checkout renders event summary and total amount', (
    tester,
  ) async {
    final controller = OrderController();
    controller.event = EventModel(
      id: 7,
      title: 'Trip Wisata Alam Bromo',
      eventDate: DateTime(2027, 2, 14, 5),
      location: 'Titik Kumpul FTI',
      price: 350000,
      quota: 40,
      quotaRemaining: 38,
    );
    Get.put<OrderController>(controller);

    await tester.pumpWidget(const GetMaterialApp(home: OrderView()));
    await tester.pumpAndSettle();

    expect(find.text('Trip Wisata Alam Bromo'), findsOneWidget);
    expect(find.text('Titik Kumpul FTI'), findsOneWidget);
    expect(find.textContaining('350.000'), findsNWidgets(3));
    expect(find.text('Buat Pesanan'), findsOneWidget);
    expect(find.text('Maksimal 38 tiket'), findsOneWidget);
  });

  testWidgets('expired order resets checkout state after a failed payment', (
    tester,
  ) async {
    final api = FakeApiProvider()
      ..createdOrder = const OrderModel(
        orderId: 21,
        quantity: 1,
        totalAmount: 50000,
        status: 'pending',
      )
      ..payError = ApiException(
        'Order sudah kedaluwarsa, silakan buat pesanan baru',
        statusCode: 422,
        code: 'ORDER_EXPIRED',
      );
    final controller = OrderController(repository: OrderRepository(api: api))
      ..event = EventModel(
        id: 2,
        title: 'Pameran Seni Rupa Nusantara',
        eventDate: DateTime(2026, 12, 27, 10),
        location: 'Museum Wasaka',
        price: 50000,
        quota: 80,
        quotaRemaining: 10,
      );
    Get.put<OrderController>(controller);
    await tester.pumpWidget(const GetMaterialApp(home: SizedBox()));

    await controller.createOrder();
    expect(controller.createdOrder.value, isNotNull);
    controller.selectedImage.value = XFile('/tmp/proof.png');

    await controller.pay();
    await tester.pump();

    expect(controller.createdOrder.value, isNull);
    expect(controller.selectedImage.value, isNull);
    expect(controller.errorMessage.value, contains('kedaluwarsa'));
    expect(controller.isPaying.value, isFalse);

    await tester.pump(const Duration(seconds: 4));
  });
}
