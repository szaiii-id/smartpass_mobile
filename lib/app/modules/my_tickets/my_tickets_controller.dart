import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/network/api_exception.dart';
import '../../data/models/ticket_model.dart';
import '../../data/repositories/ticket_repository.dart';
import '../auth/auth_controller.dart';
import 'ticket_pdf_service.dart';

class MyTicketsController extends GetxController {
  MyTicketsController({TicketRepository? repository})
    : repository = repository ?? TicketRepository();

  final TicketRepository repository;
  final TicketPdfService pdfService = TicketPdfService();

  final tickets = <TicketModel>[].obs;
  final isLoading = true.obs;
  final isRefreshing = false.obs;
  final fromCache = false.obs;
  final warning = RxnString();
  final errorMessage = RxnString();

  int? get _userId => Get.find<AuthController>().user.value?.id;

  @override
  void onInit() {
    super.onInit();
    fetch();
  }

  Future<void> fetch({bool refresh = false}) async {
    final userId = _userId;
    if (userId == null) {
      isLoading.value = false;
      errorMessage.value = 'Sesi tidak ditemukan. Silakan masuk kembali.';
      return;
    }

    if (refresh) {
      isRefreshing.value = true;
    } else {
      isLoading.value = true;
    }
    errorMessage.value = null;
    warning.value = null;

    try {
      final result = await repository.fetchMyTickets(userId);
      tickets.assignAll(result.tickets);
      fromCache.value = result.fromCache;
      warning.value = result.warning;
    } on ApiException catch (error) {
      errorMessage.value = error.message;
    } catch (_) {
      errorMessage.value = 'Gagal memuat tiket.';
    } finally {
      isLoading.value = false;
      isRefreshing.value = false;
    }
  }

  Future<void> sharePdf(TicketModel ticket) => _export(ticket, print: false);
  Future<void> printPdf(TicketModel ticket) => _export(ticket, print: true);

  Future<void> _export(TicketModel ticket, {required bool print}) async {
    final buyerName = Get.find<AuthController>().displayName;
    try {
      await pdfService.export(
        ticket: ticket,
        buyerName: buyerName,
        print: print,
      );
    } catch (_) {
      Get.snackbar(
        'Gagal',
        print
            ? 'Layanan cetak tidak tersedia.'
            : 'PDF tidak dapat dibagikan pada perangkat ini.',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
    }
  }

  Future<void> logout() => Get.find<AuthController>().logout();
}

class MyTicketsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MyTicketsController>(() => MyTicketsController());
  }
}
