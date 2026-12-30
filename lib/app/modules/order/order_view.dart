import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/event_artwork.dart';
import '../../data/models/order_model.dart';
import 'order_controller.dart';

class OrderView extends GetView<OrderController> {
  const OrderView({super.key});

  @override
  Widget build(BuildContext context) {
    final event = controller.event;
    if (event == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Checkout')),
        body: const SafeArea(
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(28),
              child: Text(
                'Acara tidak ditemukan. Pilih acara dari katalog.',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      );
    }
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
                  child: Row(
                    children: [
                      IconButton.filledTonal(
                        style: IconButton.styleFrom(
                          backgroundColor: context.colors.surface,
                          foregroundColor: context.colors.brand,
                          minimumSize: const Size.square(48),
                        ),
                        onPressed: Get.back,
                        tooltip: 'Kembali',
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Obx(
                          () => Text(
                            controller.createdOrder.value == null
                                ? 'Checkout'
                                : 'Pembayaran',
                            style: context.display(27),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Obx(() {
                    final order = controller.createdOrder.value;
                    return SingleChildScrollView(
                      key: ValueKey(order?.orderId),
                      padding: const EdgeInsets.fromLTRB(20, 6, 20, 22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: EventSummary(event: event),
                            ),
                          ),
                          const SizedBox(height: 18),
                          if (order == null)
                            const _CheckoutStage()
                          else
                            _PaymentStage(order: order),
                        ],
                      ),
                    );
                  }),
                ),
                const _BottomBar(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckoutStage extends GetView<OrderController> {
  const _CheckoutStage();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  runSpacing: 10,
                  spacing: 8,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Jumlah tiket',
                          style: context.sans(16, weight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Maksimal ${controller.maxQuantity} tiket',
                          style: context.sans(12, color: c.muted),
                        ),
                      ],
                    ),
                    Obx(() {
                      final quantity = controller.quantity.value;
                      final busy = controller.isCreating.value;
                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton.filledTonal(
                            style: IconButton.styleFrom(
                              backgroundColor: c.surfaceAlt,
                              foregroundColor: c.ink,
                            ),
                            tooltip: 'Kurangi tiket',
                            icon: const Icon(Icons.remove_rounded),
                            onPressed: busy || quantity <= 1
                                ? null
                                : controller.decrement,
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Text(
                              '$quantity',
                              style: context.display(20),
                            ),
                          ),
                          IconButton.filled(
                            tooltip: 'Tambah tiket',
                            icon: const Icon(Icons.add_rounded),
                            onPressed:
                                busy || quantity >= controller.maxQuantity
                                ? null
                                : controller.increment,
                          ),
                        ],
                      );
                    }),
                  ],
                ),
                const Divider(height: 38),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 8,
                  children: [
                    Text(
                      'Harga per tiket',
                      style: context.sans(15, color: c.muted),
                    ),
                    Text(
                      formatRupiah(controller.event!.price),
                      style: context.sans(16, weight: FontWeight.w600),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'Subtotal',
                      style: context.sans(17, weight: FontWeight.w700),
                    ),
                    Obx(
                      () => Text(
                        formatRupiah(controller.totalAmount),
                        style: context.display(22),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        const _TimeNotice(),
      ],
    );
  }
}

class _TimeNotice extends StatelessWidget {
  const _TimeNotice({this.payment = false});
  final bool payment;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = payment ? c.warning : c.brand;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: payment ? c.warningBg : c.brandSoft,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(Icons.schedule_rounded, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              payment
                  ? 'Kirim bukti dalam 15 menit sejak pesanan dibuat.'
                  : 'Kursi ditahan 15 menit setelah pesanan dibuat.',
              style: context.sans(
                14,
                weight: FontWeight.w600,
                color: color,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentStage extends GetView<OrderController> {
  const _PaymentStage({required this.order});
  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final print = AppColors.light;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            color: c.surface,
            gradient: dark
                ? LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [c.paper, print.brandSoft],
                  )
                : null,
          ),
          child: Column(
            crossAxisAlignment: dark
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.start,
            children: [
              Text(
                'Total pembayaran',
                style: context.sans(16, color: print.muted),
              ),
              const SizedBox(height: 9),
              Text(
                formatRupiah(order.totalAmount),
                style: context.display(31, color: print.ink),
              ),
              const SizedBox(height: 12),
              Text(
                'Pesanan #${order.orderId}  •  ${order.quantity} tiket',
                style: context.sans(
                  14,
                  weight: FontWeight.w600,
                  color: print.brand,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        const _TimeNotice(payment: true),
        const SizedBox(height: 26),
        Text('Unggah bukti transfer', style: context.display(20)),
        const SizedBox(height: 6),
        Text(
          'JPG, PNG atau WebP • Maks. 5 MB',
          style: context.sans(14, color: c.muted),
        ),
        const SizedBox(height: 16),
        Obx(() {
          final image = controller.selectedImage.value;
          final busy = controller.isPaying.value;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  for (final source in [
                    ImageSource.camera,
                    ImageSource.gallery,
                  ]) ...[
                    if (source == ImageSource.gallery)
                      const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          backgroundColor: c.surface,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 13,
                          ),
                        ),
                        onPressed: busy
                            ? null
                            : () => controller.pickImage(source),
                        icon: Icon(
                          source == ImageSource.camera
                              ? Icons.photo_camera_outlined
                              : Icons.photo_library_outlined,
                          size: 20,
                          color: c.brand,
                        ),
                        label: Text(
                          source == ImageSource.camera ? 'Kamera' : 'Galeri',
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              if (busy) ...[
                const SizedBox(height: 16),
                LinearProgressIndicator(value: controller.uploadProgress.value),
                const SizedBox(height: 8),
                Text(
                  'Mengunggah bukti… ${(controller.uploadProgress.value * 100).round()}%',
                  style: context.sans(14),
                ),
              ],
              if (controller.errorMessage.value != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    controller.errorMessage.value!,
                    style: context.sans(14, color: c.danger),
                  ),
                ),
              if (image != null) ...[
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Image.file(
                    File(image.path),
                    height: 192,
                    cacheHeight:
                        (192 * MediaQuery.devicePixelRatioOf(context)).ceil(),
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) =>
                        Text(image.name, style: context.sans(14)),
                  ),
                ),
              ],
            ],
          );
        }),
      ],
    );
  }
}

class _BottomBar extends GetView<OrderController> {
  const _BottomBar();
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
    child: Obx(() {
      final payment = controller.createdOrder.value != null;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!payment) ...[
            Text(
              'Total pembayaran',
              style: context.sans(15, color: context.colors.muted),
            ),
            const SizedBox(height: 4),
            Text(
              formatRupiah(controller.totalAmount),
              style: context.display(30),
            ),
            const SizedBox(height: 18),
            FilledButton(
              key: const Key('createOrderButton'),
              onPressed:
                  controller.isCreating.value || controller.maxQuantity == 0
                  ? null
                  : controller.createOrder,
              child: Text(
                controller.isCreating.value ? 'Membuat…' : 'Buat Pesanan',
              ),
            ),
          ] else
            FilledButton(
              key: const Key('payButton'),
              onPressed: controller.canPay ? controller.pay : null,
              child: Text(
                controller.isPaying.value ? 'Mengunggah…' : 'Kirim Bukti',
              ),
            ),
        ],
      );
    }),
  );
}
