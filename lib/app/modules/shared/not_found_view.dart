import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme/app_theme.dart';
import '../../routes/app_routes.dart';

class NotFoundView extends StatelessWidget {
  const NotFoundView({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Scaffold(
      appBar: AppBar(title: const Text('Tidak ditemukan')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.explore_off_outlined, size: 56, color: colors.muted),
              const SizedBox(height: 16),
              Text(
                'Halaman tidak ditemukan',
                style: context.display(22),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Tautan mungkin sudah berubah atau tidak tersedia lagi.',
                textAlign: TextAlign.center,
                style: context.sans(13, color: colors.muted),
              ),
              const SizedBox(height: 22),
              FilledButton(
                onPressed: () => Get.offAllNamed(AppRoutes.splash),
                child: const Text('Kembali ke awal'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
