import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/network/api_exception.dart';
import '../../data/models/api_results.dart';
import '../../data/repositories/ticket_repository.dart';
import '../auth/auth_controller.dart';

/// Result of a validation request. The controller deliberately does not show
/// any UI; the view owns the bottom sheet. This keeps the validation flow free
/// of overlapping Navigator/Overlay transitions.
class ScanOutcome {
  const ScanOutcome({this.result, this.error});

  final ValidationResult? result;
  final String? error;

  bool get isSuccess => result != null;
}

class OfficerScannerController extends GetxController {
  OfficerScannerController({TicketRepository? repository})
    : repository = repository ?? TicketRepository();

  final TicketRepository repository;

  final cameraController = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
    detectionSpeed: DetectionSpeed.noDuplicates,
    torchEnabled: false,
  );

  final isProcessing = false.obs;
  final isTorchOn = false.obs;

  DateTime? _lastScanAt;
  String? _lastCode;

  /// Handles a camera capture. Returns null when the capture is a duplicate or
  /// another request is still running.
  Future<ScanOutcome?> onDetect(BarcodeCapture capture) async {
    if (isProcessing.value) return null;

    final code = capture.barcodes
        .map((barcode) => barcode.rawValue)
        .firstWhere(
          (value) => value != null && value.trim().isNotEmpty,
          orElse: () => null,
        )
        ?.trim();
    if (code == null || code.isEmpty) return null;

    final now = DateTime.now();
    if (code == _lastCode &&
        _lastScanAt != null &&
        now.difference(_lastScanAt!) < const Duration(seconds: 3)) {
      return null;
    }
    _lastCode = code;
    _lastScanAt = now;

    return validate(code);
  }

  /// Validates a ticket code and returns the outcome. The camera is stopped
  /// during the request and stays stopped until [resumeCamera] is called by the
  /// view after the result sheet is dismissed.
  Future<ScanOutcome?> validate(String code) async {
    final trimmed = code.trim();
    if (trimmed.isEmpty || isProcessing.value) return null;

    isProcessing.value = true;
    try {
      await cameraController.stop();
    } catch (_) {
      // Camera may be unavailable or already stopped.
    }

    HapticFeedback.mediumImpact();
    try {
      final result = await repository.validateTicket(trimmed);
      if (!result.valid) {
        await HapticFeedback.heavyImpact();
      }
      return ScanOutcome(result: result);
    } on ApiException catch (error) {
      await HapticFeedback.heavyImpact();
      return ScanOutcome(error: error.message);
    } catch (_) {
      await HapticFeedback.heavyImpact();
      return const ScanOutcome(error: 'Gagal memvalidasi tiket.');
    } finally {
      isProcessing.value = false;
    }
  }

  Future<void> resumeCamera() async {
    try {
      await cameraController.start();
    } catch (_) {
      // Permission denied / no camera: manual input remains available.
    }
  }

  Future<void> toggleTorch() async {
    try {
      await cameraController.toggleTorch();
      isTorchOn.value = cameraController.value.torchState == TorchState.on;
    } catch (_) {
      Get.snackbar(
        'Tidak tersedia',
        'Senter kamera tidak dapat digunakan.',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
    }
  }

  Future<void> logout() => Get.find<AuthController>().logout();

  @override
  void onClose() {
    unawaited(cameraController.dispose());
    super.onClose();
  }
}

class ScannerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<OfficerScannerController>(() => OfficerScannerController());
  }
}
