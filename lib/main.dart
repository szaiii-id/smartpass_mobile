import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app/core/config/env.dart';
import 'app/core/config/release_guard.dart';
import 'app/core/theme/app_theme.dart';
import 'app/core/theme/theme_controller.dart';
import 'app/data/repositories/event_repository.dart';
import 'app/modules/auth/auth_controller.dart';
import 'app/modules/server_settings/server_settings_controller.dart';
import 'app/modules/shared/not_found_view.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  assertSecureBaseUrl(
    baseUrl: Env.baseUrl,
    allowInsecure: Env.allowInsecureBaseUrl,
    releaseMode: kReleaseMode,
  );
  final themeController = Get.put(ThemeController());
  final serverSettings = Get.put(ServerSettingsController(), permanent: true);
  // Enqueue both secure-storage reads before the synchronous locale-data setup
  // so the platform worker runs while intl builds its tables.
  final preferencesLoaded = Future.wait([
    themeController.load(),
    serverSettings.load(),
  ]);
  initializeDateFormatting('id_ID', null);
  await preferencesLoaded;
  runApp(const SmartPassApp());
}

class SmartPassApp extends StatelessWidget {
  const SmartPassApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    return Obx(
      () => GetMaterialApp(
        title: 'SmartPass',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: themeController.mode.value,
        initialBinding: AppBinding(),
        initialRoute: AppRoutes.splash,
        getPages: AppPages.pages,
        unknownRoute: GetPage(
          name: AppRoutes.notFound,
          page: () => const NotFoundView(),
        ),
        builder: (context, child) => child ?? const SizedBox.shrink(),
      ),
    );
  }
}

/// Global, permanent dependencies. Module-specific controllers are registered
/// by their route bindings so they are disposed automatically.
class AppBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<EventRepository>(EventRepository(), permanent: true);
    Get.put<AuthController>(AuthController(), permanent: true);
  }
}
