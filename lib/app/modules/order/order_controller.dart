import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/network/api_exception.dart';
import '../../data/models/event_model.dart';
import '../../data/models/order_model.dart';
import '../../data/repositories/order_repository.dart';
import '../../routes/app_routes.dart';

class OrderController extends GetxController {
  OrderController({OrderRepository? repository})
    : repository = repository ?? OrderRepository();

  final OrderRepository repository;

  EventModel? event;
  final quantity = 1.obs;
  final isCreating = false.obs;
  final isPaying = false.obs;
  final createdOrder = Rxn<OrderModel>();
  final selectedImage = Rxn<XFile>();
  final uploadProgress = 0.0.obs;
  final errorMessage = RxnString();

  final _picker = ImagePicker();

  int get maxQuantity {
    final remaining = event?.quotaRemaining ?? 0;
    if (remaining <= 0) return 0;
    return remaining > 100 ? 100 : remaining;
  }

  int get totalAmount => (event?.price ?? 0) * quantity.value;
  bool get hasEvent => event != null;
  bool get canPay =>
      createdOrder.value != null &&
      selectedImage.value != null &&
      !isPaying.value;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is EventModel) {
      event = args;
      quantity.value = 1;
    }
  }

  void increment() {
    if (createdOrder.value != null) return;
    if (quantity.value < maxQuantity) quantity.value++;
  }

  void decrement() {
    if (createdOrder.value != null) return;
    if (quantity.value > 1) quantity.value--;
  }

  Future<void> createOrder() async {
    final selectedEvent = event;
    if (selectedEvent == null) return;
    isCreating.value = true;
    errorMessage.value = null;
    try {
      final order = await repository.createOrder(
        eventId: selectedEvent.id,
        quantity: quantity.value,
      );
      createdOrder.value = order;
    } on ApiException catch (error) {
      errorMessage.value = error.message;
      _showError(error.message);
    } catch (_) {
      _showError('Gagal membuat pesanan.');
    } finally {
      isCreating.value = false;
    }
  }

  Future<void> pickImage(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        imageQuality: 75,
        maxWidth: 1600,
      );
      if (picked != null) selectedImage.value = picked;
    } catch (_) {
      _showError('Tidak dapat membuka kamera atau galeri.');
    }
  }

  Future<void> pay() async {
    final order = createdOrder.value;
    final image = selectedImage.value;
    if (order == null) {
      _showError('Buat pesanan terlebih dahulu.');
      return;
    }
    if (image == null) {
      _showError('Pilih bukti pembayaran terlebih dahulu.');
      return;
    }

    isPaying.value = true;
    uploadProgress.value = 0;
    errorMessage.value = null;
    try {
      final result = await repository.payOrder(
        orderId: order.orderId,
        filePath: image.path,
        onProgress: (sent, total) {
          if (total > 0) {
            uploadProgress.value = sent / total;
          }
        },
      );
      uploadProgress.value = 1;
      Get.snackbar(
        'Pembayaran berhasil',
        '${result.tickets.length} tiket berhasil diterbitkan.',
        backgroundColor: Colors.green.shade700,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
      Get.offNamed(AppRoutes.myTickets);
    } on ApiException catch (error) {
      if (error.code == 'ORDER_EXPIRED') {
        // The hold lapsed and its quota was released: drop the stale order so
        // the customer returns to checkout and can create a fresh one.
        uploadProgress.value = 0;
        createdOrder.value = null;
        selectedImage.value = null;
      }
      errorMessage.value = error.message;
      _showError(error.message);
    } catch (_) {
      _showError('Gagal mengunggah bukti pembayaran.');
    } finally {
      isPaying.value = false;
    }
  }

  void _showError(String message) {
    Get.snackbar(
      'Gagal',
      message,
      backgroundColor: Colors.red.shade600,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
    );
  }
}

class OrderBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<OrderController>(() => OrderController());
  }
}
