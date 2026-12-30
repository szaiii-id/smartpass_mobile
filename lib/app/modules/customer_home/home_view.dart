import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/theme_mode_button.dart';
import '../auth/auth_controller.dart';
import '../shared/app_bottom_nav.dart';
import 'event_card.dart';
import 'home_controller.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final colors = context.colors;

    final typing = MediaQuery.viewInsetsOf(context).bottom > 0;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            if (!typing)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 12, 0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Halo, ${auth.displayName}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.sans(15, color: colors.muted),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Jelajah Acara',
                            style: context.display(30, height: 1.1),
                          ),
                        ],
                      ),
                    ),
                    const ThemeModeButton(),
                    _AvatarCircle(initials: _initials(auth.displayName)),
                  ],
                ),
              ),
            Padding(
              key: const ValueKey('catalogSearch'),
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
              child: TextField(
                key: const Key('searchField'),
                controller: controller.searchController,
                onChanged: controller.onQueryChanged,
                textInputAction: TextInputAction.search,
                style: context.sans(15),
                decoration: InputDecoration(
                  hintText: 'Cari acara atau lokasi',
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  suffixIcon: Obx(
                    () => controller.query.value.isEmpty
                        ? const SizedBox.shrink()
                        : IconButton(
                            tooltip: 'Hapus pencarian',
                            onPressed: controller.clearSearch,
                            icon: const Icon(Icons.close_rounded, size: 18),
                          ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Obx(
                () => AnimatedSwitcher(
                  duration: appMotion(
                    context,
                    const Duration(milliseconds: 200),
                  ),
                  child: _content(context),
                ),
              ),
            ),
            if (!typing)
              AppBottomNav(
                activeIndex: 0,
                onTap: (index) {
                  if (index == 1) controller.openMyTickets();
                  if (index == 2) controller.logout();
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _content(BuildContext context) {
    final colors = context.colors;
    if (controller.isLoading.value && controller.events.isEmpty) {
      return const _HomeSkeleton(key: ValueKey('skeleton'));
    }
    if (controller.errorMessage.value != null && controller.events.isEmpty) {
      return _ErrorState(
        key: const ValueKey('error'),
        message: controller.errorMessage.value!,
        onRetry: controller.fetch,
      );
    }
    if (controller.events.isEmpty) {
      return _EmptyState(
        key: const ValueKey('empty'),
        query: controller.query.value,
      );
    }

    final hero = controller.events.first;
    final rest = controller.events.skip(1).toList(growable: false);
    final itemCount = 1 + (rest.isEmpty ? 0 : 1 + rest.length);

    return RefreshIndicator(
      key: const ValueKey('list'),
      onRefresh: () => controller.fetch(refresh: true),
      edgeOffset: 4,
      child: ListView.builder(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        itemCount: itemCount,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (controller.isLoading.value)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        minHeight: 3,
                        color: colors.brand,
                        backgroundColor: colors.surfaceAlt,
                      ),
                    ),
                  ),
                if (controller.errorMessage.value != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          size: 16,
                          color: colors.danger,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            controller.errorMessage.value!,
                            style: context.sans(12, color: colors.danger),
                          ),
                        ),
                        TextButton(
                          onPressed: controller.fetch,
                          child: const Text('Coba lagi'),
                        ),
                      ],
                    ),
                  ),
                FeaturedEventCard(
                  event: hero,
                  onTap: () => controller.openOrder(hero),
                ),
                if (rest.isNotEmpty) const SizedBox(height: 20),
              ],
            );
          }
          if (index == 1) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Acara lainnya',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.display(20),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${rest.length} acara',
                    style: context.sans(
                      14,
                      weight: FontWeight.w700,
                      color: colors.brand,
                    ),
                  ),
                ],
              ),
            );
          }
          final event = rest[index - 2];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: EventCard(
              event: event,
              onTap: () => controller.openOrder(event),
            ),
          );
        },
      ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'SP';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1);
    }
    return '${parts[0][0]}${parts[1][0]}';
  }
}

class _AvatarCircle extends StatelessWidget {
  const _AvatarCircle({required this.initials});

  final String initials;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.brandSoft,
        shape: BoxShape.circle,
      ),
      child: Text(
        initials.toUpperCase(),
        style: context.sans(15, weight: FontWeight.w700, color: colors.brand),
      ),
    );
  }
}

class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final block = BoxDecoration(
      color: colors.surfaceAlt,
      borderRadius: BorderRadius.circular(18),
    );
    Widget rowBlock() => Container(
      height: 104,
      decoration: block,
      margin: const EdgeInsets.only(bottom: 12),
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      children: [
        Container(
          height: 272,
          decoration: BoxDecoration(
            color: colors.surfaceAlt,
            borderRadius: BorderRadius.circular(22),
          ),
        ),
        const SizedBox(height: 20),
        rowBlock(),
        rowBlock(),
      ],
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({super.key, required this.message, required this.onRetry});

  final String message;
  final Future<void> Function({bool refresh}) onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_rounded, size: 48, color: colors.muted),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: context.sans(13.5),
            ),
            const SizedBox(height: 18),
            OutlinedButton(
              onPressed: () => onRetry(),
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({super.key, required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.confirmation_number_outlined,
              size: 52,
              color: colors.muted,
            ),
            const SizedBox(height: 12),
            Text(
              query.isEmpty
                  ? 'Belum ada acara yang tersedia.'
                  : 'Tidak ada acara yang cocok dengan "$query".',
              textAlign: TextAlign.center,
              style: context.sans(13.5),
            ),
          ],
        ),
      ),
    );
  }
}
