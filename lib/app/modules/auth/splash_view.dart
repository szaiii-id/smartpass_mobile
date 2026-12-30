import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme/app_theme.dart';
import '../../data/repositories/event_repository.dart';
import '../../routes/app_routes.dart';
import 'auth_controller.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _intro;
  Worker? _worker;
  Worker? _prefetchWorker;

  @override
  void initState() {
    super.initState();
    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    final auth = Get.find<AuthController>();
    // Warm the customer catalog while the splash animation is still playing.
    _prefetchWorker = ever<bool>(auth.isInitialized, (ready) {
      if (ready) _prefetchEvents(auth);
    });
    if (auth.isInitialized.value) _prefetchEvents(auth);
    // Session restoration already runs in parallel. Skipping cancels the
    // ticker but must still wait for the same session check.
    _intro.forward().whenCompleteOrCancel(_checkSession);
  }

  void _prefetchEvents(AuthController auth) {
    if (!auth.isCustomer || !Get.isRegistered<EventRepository>()) return;
    unawaited(
      Get.find<EventRepository>().prefetch().catchError((Object _) {}),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) _intro.value = 1;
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
    _intro.dispose();
    _worker?.dispose();
    _prefetchWorker?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: context.colors.canvas,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: () => _intro.value = 1,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              dark ? 'assets/splash/night.png' : 'assets/splash/day.png',
              fit: BoxFit.cover,
              alignment: const Alignment(0, -0.25),
              excludeFromSemantics: true,
            ),
            SafeArea(
              child: Align(
                alignment: const Alignment(0, -0.45),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.sizeOf(context).height * 0.5,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: _SplashBrand(progress: _intro),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SplashBrand extends StatelessWidget {
  const _SplashBrand({required this.progress});

  final Animation<double> progress;

  Widget _reveal(Interval interval, Widget child) {
    final opacity = progress.drive(CurveTween(curve: interval));
    return FadeTransition(
      opacity: opacity,
      child: SlideTransition(
        position: opacity.drive(
          Tween(begin: const Offset(0, 0.4), end: Offset.zero),
        ),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 350,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: SizedBox(
              width: 230,
              height: 158,
              child: AnimatedBuilder(
                animation: progress,
                builder: (_, _) => _Tickets(time: progress.value),
              ),
            ),
          ),
          _reveal(
            const Interval(0.2, 0.7, curve: Curves.easeOutCubic),
            FittedBox(
              child: Text(
                'SmartPass',
                style: context.display(52, height: 64 / 52, letterSpacing: -2),
              ),
            ),
          ),
          const SizedBox(height: 9),
          _reveal(
            const Interval(0.5, 1, curve: Curves.easeOutCubic),
            SizedBox(
              width: 300,
              child: Text(
                'Tiket acara, destinasi, dan pengalaman dalam satu aplikasi.',
                textAlign: TextAlign.center,
                style: context.sans(
                  15,
                  height: 23 / 15,
                  weight: FontWeight.w400,
                  letterSpacing: -0.15,
                  color: context.colors.slate,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tickets extends StatelessWidget {
  const _Tickets({required this.time});

  final double time;

  @override
  Widget build(BuildContext context) {
    final open = const Interval(
      0,
      0.5,
      curve: Curves.easeOutCubic,
    ).transform(time);
    final scan = const Interval(
      0.35,
      0.85,
      curve: Curves.easeInOut,
    ).transform(time);
    final sparkle = const Interval(0.45, 0.9).transform(time);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Positions include the shadow margins in the two FigCraft exports.
        Positioned(
          left: 35 - 14 * open,
          top: 75 - 64 * open,
          child: Transform.rotate(
            angle: 0.21 * open,
            child: Opacity(
              opacity: open,
              child: Image.asset(
                'assets/splash/gold.png',
                width: 160,
                height: 114,
              ),
            ),
          ),
        ),
        Positioned(
          left: 31 + 14 * open,
          top: 75 - 50 * open,
          child: Transform.rotate(
            angle: -0.19 * open,
            child: Image.asset(
              'assets/splash/ticket.png',
              width: 168,
              height: 122,
            ),
          ),
        ),
        Positioned(
          left: 36 + 136 * scan,
          top: 31 - 27 * scan,
          child: Transform.rotate(
            angle: -0.19,
            child: Opacity(
              opacity: (4 * scan * (1 - scan)).clamp(0, 1),
              child: Image.asset(
                'assets/splash/scan.png',
                width: 36,
                height: 116,
              ),
            ),
          ),
        ),
        Opacity(
          opacity: sparkle,
          child: Image.asset(
            'assets/splash/sparkles.png',
            width: 230,
            height: 130,
          ),
        ),
      ],
    );
  }
}
