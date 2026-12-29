import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../modules/auth/auth_controller.dart';
import '../modules/auth/login_view.dart';
import '../modules/auth/splash_view.dart';
import '../modules/customer_home/home_controller.dart';
import '../modules/customer_home/home_view.dart';
import '../modules/my_tickets/my_tickets_controller.dart';
import '../modules/my_tickets/my_tickets_view.dart';
import '../modules/officer_scanner/scanner_controller.dart';
import '../modules/officer_scanner/scanner_view.dart';
import '../modules/order/order_controller.dart';
import '../modules/order/order_view.dart';
import '../modules/shared/not_found_view.dart';
import 'app_routes.dart';

class AuthMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final auth = Get.find<AuthController>();
    if (!auth.isInitialized.value) {
      return const RouteSettings(name: AppRoutes.splash);
    }
    if (!auth.isLoggedIn) {
      return const RouteSettings(name: AppRoutes.login);
    }
    return null;
  }
}

class RoleMiddleware extends GetMiddleware {
  RoleMiddleware(this.requiredRole);

  final String requiredRole;

  @override
  RouteSettings? redirect(String? route) {
    final auth = Get.find<AuthController>();
    if (!auth.isLoggedIn) {
      return const RouteSettings(name: AppRoutes.login);
    }
    if (auth.user.value?.role != requiredRole) {
      final role = auth.user.value?.role;
      if (role != 'officer' && role != 'customer') {
        return const RouteSettings(name: AppRoutes.login);
      }
      return RouteSettings(
        name: auth.isOfficer
            ? AppRoutes.officerScanner
            : AppRoutes.customerHome,
      );
    }
    return null;
  }
}

abstract class AppPages {
  static final pages = <GetPage>[
    GetPage(name: AppRoutes.splash, page: () => const SplashView()),
    GetPage(name: AppRoutes.login, page: () => const LoginView()),
    GetPage(
      name: AppRoutes.customerHome,
      page: () => const HomeView(),
      binding: HomeBinding(),
      middlewares: [AuthMiddleware(), RoleMiddleware('customer')],
    ),
    GetPage(
      name: AppRoutes.order,
      page: () => const OrderView(),
      binding: OrderBinding(),
      middlewares: [AuthMiddleware(), RoleMiddleware('customer')],
    ),
    GetPage(
      name: AppRoutes.myTickets,
      page: () => const MyTicketsView(),
      binding: MyTicketsBinding(),
      middlewares: [AuthMiddleware(), RoleMiddleware('customer')],
    ),
    GetPage(
      name: AppRoutes.officerScanner,
      page: () => const ScannerView(),
      binding: ScannerBinding(),
      middlewares: [AuthMiddleware(), RoleMiddleware('officer')],
    ),
    GetPage(name: AppRoutes.notFound, page: () => const NotFoundView()),
  ];
}
