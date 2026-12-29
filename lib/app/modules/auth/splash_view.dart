import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/perforated_divider.dart';
import '../../routes/app_routes.dart';
import 'auth_controller.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  Worker? _worker;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkSession());
  }

  void _checkSession() {
    if (!mounted) return;
    final auth = Get.find<AuthController>();
    if (auth.isInitialized.value) {
      _navigate(auth);
      return;
    }
    _worker = ever<bool>(auth.isInitialized, (ready) {
      if (ready) _navigate(auth);
    });
    // Cover the tiny race where session loading finished between the check
    // above and the worker registration.
    if (auth.isInitialized.value) _navigate(auth);
  }

  void _navigate(AuthController auth) {
    if (!mounted) return;
    if (!auth.isLoggedIn) {
      Get.offAllNamed(AppRoutes.login);
    } else if (auth.isOfficer) {
      Get.offAllNamed(AppRoutes.officerScanner);
    } else if (auth.isCustomer) {
      Get.offAllNamed(AppRoutes.customerHome);
    } else {
      Get.offAllNamed(AppRoutes.login);
    }
  }

  @override
  void dispose() {
    _worker?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final topInset = MediaQuery.paddingOf(context).top;
    return Scaffold(
      backgroundColor: colors.canvas,
      body: Stack(
        children: [
          Positioned(
            right: -70,
            top: -60,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.brand.withValues(alpha: 0.07),
              ),
            ),
          ),
          Positioned(
            left: 24,
            top: topInset + 28,
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: colors.brand,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(
                Icons.confirmation_number_outlined,
                size: 34,
                color: colors.onBrand,
              ),
            ),
          ),
          Positioned(
            left: 24,
            right: 24,
            bottom: 132,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StitchMotif(
                  color: colors.accent,
                  width: 96,
                  height: 28,
                  strokeWidth: 3,
                ),
                const SizedBox(height: 14),
                Text('SmartPass', style: context.display(48, height: 1.02)),
                const SizedBox(height: 12),
                SizedBox(
                  width: 300,
                  child: Text(
                    'Tiket acara, destinasi, dan pengalaman dalam satu aplikasi.',
                    style: context.sans(15, color: colors.muted, height: 1.45),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'E-TICKET · BANJARMASIN',
                  style: context.mono(
                    10,
                    weight: FontWeight.w600,
                    letterSpacing: 1.5,
                    color: colors.muted,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: SizedBox(
                height: 4,
                child: Stack(
                  children: [
                    Container(color: colors.surfaceAlt),
                    FractionallySizedBox(
                      widthFactor: 0.36,
                      child: Container(color: colors.brand),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
