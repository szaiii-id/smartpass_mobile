import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/theme/app_theme.dart';
import '../auth/auth_controller.dart';
import '../server_settings/server_settings_sheet.dart';
import 'scan_result_sheet.dart';
import 'scanner_controller.dart';

final _scannerPaper = AppColors.dark.ink;
final _scannerInk = AppColors.dark.inverseSurface;
final _scannerMuted = AppColors.dark.slate;
final _scannerAccent = AppColors.dark.brand;

class ScannerView extends GetView<OfficerScannerController> {
  const ScannerView({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final colors = context.colors;
    final background = colors.inverseSurface;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: background,
        resizeToAvoidBottomInset: false,
        body: Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(
              child: MobileScanner(
                controller: controller.cameraController,
                onDetect: (capture) => _onDetect(context, capture),
                errorBuilder: (context, error) => _CameraError(error: error),
              ),
            ),
            IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      background.withValues(alpha: 0.78),
                      background.withValues(alpha: 0.15),
                      background.withValues(alpha: 0.15),
                      background.withValues(alpha: 0.88),
                    ],
                    stops: const [0, 0.24, 0.72, 1],
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 16, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Pindai Tiket',
                                style: context.display(
                                  29,
                                  color: _scannerPaper,
                                  height: 1.1,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                'Petugas • ${auth.displayName}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.sans(15, color: _scannerMuted),
                              ),
                            ],
                          ),
                        ),
                        PopupMenuButton<String>(
                          tooltip: 'Menu akun',
                          color: _scannerPaper,
                          onSelected: (value) {
                            if (value == 'server') {
                              showServerSettingsSheet(context);
                            } else if (value == 'logout') {
                              controller.logout();
                            }
                          },
                          itemBuilder: (context) => [
                            PopupMenuItem(
                              value: 'server',
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.dns_outlined,
                                    size: 18,
                                    color: _scannerInk,
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    'Server',
                                    style: context.sans(
                                      13.5,
                                      weight: FontWeight.w600,
                                      color: _scannerInk,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            PopupMenuItem(
                              value: 'logout',
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.logout_rounded,
                                    size: 18,
                                    color: _scannerInk,
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    'Keluar',
                                    style: context.sans(
                                      13.5,
                                      weight: FontWeight.w600,
                                      color: _scannerInk,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          child: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: _scannerPaper.withValues(alpha: 0.08),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: _scannerPaper.withValues(alpha: 0.22),
                              ),
                            ),
                            child: Icon(
                              Icons.more_horiz_rounded,
                              color: _scannerPaper,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: IgnorePointer(
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 28,
                                ),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: CustomPaint(
                                    size: const Size.square(326),
                                    painter: _ViewfinderPainter(
                                      bracketColor: _scannerAccent,
                                      accentColor: _scannerAccent,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 22),
                            Text(
                              'Kamera siap memindai',
                              style: context.sans(
                                18,
                                weight: FontWeight.w600,
                                color: _scannerPaper,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Posisikan kode QR di dalam bingkai.',
                              textAlign: TextAlign.center,
                              style: context.sans(14, color: _scannerMuted),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                    child: Row(
                      children: [
                        Obx(
                          () => Material(
                            color: _scannerPaper.withValues(alpha: 0.08),
                            shape: CircleBorder(
                              side: BorderSide(
                                color: _scannerPaper.withValues(alpha: 0.24),
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: controller.toggleTorch,
                              child: SizedBox(
                                width: 56,
                                height: 56,
                                child: Icon(
                                  controller.isTorchOn.value
                                      ? Icons.flash_on_rounded
                                      : Icons.flash_off_rounded,
                                  size: 22,
                                  color: controller.isTorchOn.value
                                      ? _scannerAccent
                                      : _scannerPaper,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 56),
                            child: FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: _scannerPaper,
                                foregroundColor: _scannerInk,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                              ),
                              onPressed: () => _showManualInput(context),
                              icon: const Icon(
                                Icons.keyboard_alt_outlined,
                                size: 18,
                              ),
                              label: const Text(
                                'Masukkan Kode Manual',
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Obx(() {
              if (!controller.isProcessing.value) {
                return const SizedBox.shrink();
              }
              return ColoredBox(
                color: background.withValues(alpha: 0.75),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 30,
                        height: 30,
                        child: CircularProgressIndicator(
                          color: _scannerPaper,
                          strokeWidth: 3,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Memvalidasi tiket...',
                        style: context.sans(13.5, color: _scannerPaper),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Future<void> _onDetect(BuildContext context, BarcodeCapture capture) async {
    final outcome = await controller.onDetect(capture);
    if (outcome == null || !context.mounted) return;
    await _showOutcome(context, outcome);
  }

  Future<void> _showOutcome(BuildContext context, ScanOutcome outcome) async {
    try {
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => outcome.isSuccess
            ? ScanResultSheet(result: outcome.result!)
            : ScanErrorSheet(
                message: outcome.error ?? 'Gagal memvalidasi tiket.',
              ),
      );
    } catch (_) {
      if (context.mounted) {
        Get.snackbar(
          'Gagal',
          'Hasil validasi tidak dapat ditampilkan.',
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(16),
        );
      }
    } finally {
      if (context.mounted) {
        await controller.resumeCamera();
      }
    }
  }

  Future<void> _showManualInput(BuildContext context) async {
    final code = await showDialog<String>(
      context: context,
      builder: (_) => const _ManualTicketDialog(),
    );
    if (code == null || code.trim().isEmpty || !context.mounted) return;

    // Let the dialog's reverse transition finish before opening a second modal
    // route. Pushing a bottom sheet while the dialog is still animating out is
    // what triggered Flutter's InheritedElement._dependents assertion.
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (!context.mounted) return;

    final outcome = await controller.validate(code);
    if (outcome == null || !context.mounted) return;
    await _showOutcome(context, outcome);
  }
}

class _ViewfinderPainter extends CustomPainter {
  const _ViewfinderPainter({
    required this.bracketColor,
    required this.accentColor,
  });

  final Color bracketColor;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()
      ..color = _scannerInk.withValues(alpha: .12)
      ..style = PaintingStyle.fill;
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(24),
    );
    canvas.drawRRect(rrect, fill);

    final bracket = Paint()
      ..color = bracketColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    const arm = 44.0;
    const r = 12.0;
    final w = size.width;
    final h = size.height;

    final corners = Path()
      ..moveTo(0, arm)
      ..lineTo(0, r)
      ..arcToPoint(const Offset(r, 0), radius: const Radius.circular(r))
      ..lineTo(arm, 0)
      ..moveTo(w - arm, 0)
      ..lineTo(w - r, 0)
      ..arcToPoint(Offset(w, r), radius: const Radius.circular(r))
      ..lineTo(w, arm)
      ..moveTo(0, h - arm)
      ..lineTo(0, h - r)
      ..arcToPoint(Offset(r, h), radius: const Radius.circular(r))
      ..lineTo(arm, h)
      ..moveTo(w - arm, h)
      ..lineTo(w - r, h)
      ..arcToPoint(Offset(w, h - r), radius: const Radius.circular(r))
      ..lineTo(w, h - arm);
    canvas.drawPath(corners, bracket);

    final cy = h / 2;
    final glow = Paint()
      ..color = accentColor.withValues(alpha: 0.16)
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;
    final line = Paint()
      ..color = accentColor
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(22, cy), Offset(w - 22, cy), glow);
    canvas.drawLine(Offset(22, cy), Offset(w - 22, cy), line);
  }

  @override
  bool shouldRepaint(covariant _ViewfinderPainter oldDelegate) =>
      oldDelegate.bracketColor != bracketColor ||
      oldDelegate.accentColor != accentColor;
}

class _ManualTicketDialog extends StatefulWidget {
  const _ManualTicketDialog();

  @override
  State<_ManualTicketDialog> createState() => _ManualTicketDialogState();
}

class _ManualTicketDialogState extends State<_ManualTicketDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final code = _controller.text.trim();
    if (code.isEmpty) {
      return;
    }
    Navigator.of(context).pop(code);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: const Text('Validasi manual'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Tempel kode tiket UUID atau ketik manual.',
            style: context.sans(12.5, color: context.colors.muted),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _controller,
            autofocus: true,
            textInputAction: TextInputAction.done,
            keyboardType: TextInputType.text,
            style: context.mono(13, weight: FontWeight.w500),
            decoration: const InputDecoration(
              labelText: 'Kode tiket',
              hintText: 'Tempel UUID tiket di sini',
              prefixIcon: Icon(Icons.qr_code_2_rounded, size: 20),
            ),
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Validasi')),
      ],
    );
  }
}

class _CameraError extends StatelessWidget {
  const _CameraError({required this.error});

  final MobileScannerException error;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.colors.inverseSurface,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.no_photography_outlined,
                size: 48,
                color: _scannerPaper.withValues(alpha: 0.7),
              ),
              const SizedBox(height: 12),
              Text(
                'Kamera tidak tersedia',
                style: context.sans(
                  15,
                  weight: FontWeight.w600,
                  color: _scannerPaper,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Gunakan input kode manual di bawah.',
                textAlign: TextAlign.center,
                style: context.sans(12, color: _scannerMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
