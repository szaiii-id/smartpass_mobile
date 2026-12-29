import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/event_artwork.dart';
import '../../data/models/api_results.dart';

class ScanResultSheet extends StatelessWidget {
  const ScanResultSheet({super.key, required this.result});
  final ValidationResult result;

  @override
  Widget build(BuildContext context) {
    final used =
        result.usedAt?.isNotEmpty == true ||
        result.message.toLowerCase().contains('sudah digunakan') ||
        result.message.toLowerCase().contains('sudah dipakai');
    final buyer = result.buyerName;
    final title = result.eventTitle;
    final time = result.valid ? result.checkedInAt : result.usedAt;
    final c = AppColors.dark;
    return _ResultPanel(
      success: result.valid,
      icon: result.valid ? Icons.check_rounded : Icons.close_rounded,
      title: result.valid
          ? 'Tiket Valid!'
          : used
          ? 'Tiket Sudah Dipakai'
          : 'Tiket Tidak Valid',
      message: result.valid
          ? (buyer == null || buyer.isEmpty
                ? 'Silakan masuk.'
                : 'Silakan masuk, $buyer.')
          : used
          ? 'Satu tiket hanya bisa dipakai sekali.'
          : (result.message.isEmpty
                ? 'Tiket tidak dapat digunakan.'
                : result.message),
      action: result.valid ? 'Pindai Lagi' : 'Pindai Tiket Lain',
      detail: Column(
        children: [
          if (title != null && title.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: c.surface,
                border: Border.all(color: c.border),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  EventCover(title: title, size: 65),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      style: context.sans(
                        16,
                        weight: FontWeight.w700,
                        color: c.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (!result.valid && buyer != null && buyer.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Text(
                'Pembeli: $buyer',
                style: context.sans(14, color: c.slate),
              ),
            ),
          if (time != null && time.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                '${result.valid ? 'Check-in' : 'Dipakai'}: $time',
                textAlign: TextAlign.center,
                style: context.sans(14, color: c.slate),
              ),
            ),
        ],
      ),
    );
  }
}

class ScanErrorSheet extends StatelessWidget {
  const ScanErrorSheet({super.key, required this.message});
  final String message;

  @override
  Widget build(BuildContext context) => _ResultPanel(
    success: false,
    icon: Icons.wifi_off_rounded,
    title: 'Gagal Memvalidasi',
    message: message,
    action: 'Tutup',
  );
}

class _ResultPanel extends StatelessWidget {
  const _ResultPanel({
    required this.success,
    required this.icon,
    required this.title,
    required this.message,
    required this.action,
    this.detail,
  });
  final bool success;
  final IconData icon;
  final String title;
  final String message;
  final String action;
  final Widget? detail;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.dark;
    final signal = success ? c.scanSuccess : c.scanFailure;
    final tint = Color.alphaBlend(
      signal.withValues(alpha: .22),
      c.inverseSurface,
    );
    void close() => Navigator.of(context).pop();
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(36),
          border: Border.all(color: signal.withValues(alpha: .55)),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [tint, c.inverseSurface, c.canvas],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 32, 22, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 74,
                  height: 74,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: signal,
                    border: Border.all(
                      color: c.ink.withValues(alpha: .5),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: signal.withValues(alpha: .35),
                        blurRadius: 30,
                      ),
                    ],
                  ),
                  child: Icon(icon, size: 45, color: c.ink),
                ),
              ),
              const SizedBox(height: 22),
              Text(
                title,
                textAlign: TextAlign.center,
                style: context.display(26, color: c.ink),
              ),
              const SizedBox(height: 10),
              Text(
                message,
                textAlign: TextAlign.center,
                style: context.sans(16, color: c.slate),
              ),
              if (detail != null) ...[const SizedBox(height: 22), detail!],
              const SizedBox(height: 24),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: success ? c.brand : c.paper,
                  foregroundColor: c.onBrand,
                ),
                onPressed: close,
                child: Text(action),
              ),
              if (detail != null)
                TextButton(
                  style: TextButton.styleFrom(foregroundColor: c.ink),
                  onPressed: close,
                  child: const Text('Tutup'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
