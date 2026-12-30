import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/network/api_exception.dart';
import '../../data/models/event_model.dart';
import '../../data/repositories/event_repository.dart';
import '../../routes/app_routes.dart';
import '../auth/auth_controller.dart';

class HomeController extends GetxController {
  HomeController({EventRepository? repository})
    : repository =
          repository ??
          (Get.isRegistered<EventRepository>()
              ? Get.find<EventRepository>()
              : EventRepository());

  final EventRepository repository;

  final events = <EventModel>[].obs;
  final isLoading = true.obs;
  final isRefreshing = false.obs;
  final errorMessage = RxnString();
  final query = ''.obs;

  final searchController = TextEditingController();
  Worker? _debounce;

  @override
  void onInit() {
    super.onInit();
    _debounce = debounce<String>(
      query,
      (_) => fetch(),
      time: const Duration(milliseconds: 400),
    );
    final cached = repository.cachedEvents;
    if (cached != null && query.value.isEmpty) {
      events.assignAll(cached);
    }
    if (query.value.isEmpty && repository.hasFreshCache) {
      isLoading.value = false;
      return;
    }
    fetch();
  }

  Future<void> fetch({bool refresh = false}) async {
    if (refresh) {
      isRefreshing.value = true;
    } else {
      isLoading.value = true;
    }
    errorMessage.value = null;

    try {
      final result = await repository.getEvents(search: query.value);
      events.assignAll(result);
    } on ApiException catch (error) {
      errorMessage.value = error.message;
    } catch (_) {
      errorMessage.value = 'Gagal memuat daftar event.';
    } finally {
      isLoading.value = false;
      isRefreshing.value = false;
    }
  }

  void onQueryChanged(String value) {
    query.value = value.trim();
  }

  void clearSearch() {
    searchController.clear();
    query.value = '';
  }

  void openOrder(EventModel event) {
    if (event.isSoldOut) {
      Get.snackbar(
        'Tiket habis',
        'Kuota event ini sudah habis.',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
      return;
    }
    Get.toNamed(AppRoutes.order, arguments: event);
  }

  void openMyTickets() => Get.toNamed(AppRoutes.myTickets);

  Future<void> logout() => Get.find<AuthController>().logout();

  @override
  void onClose() {
    _debounce?.dispose();
    searchController.dispose();
    super.onClose();
  }
}

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeController>(() => HomeController());
  }
}
