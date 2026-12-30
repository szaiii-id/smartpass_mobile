import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/event_artwork.dart';
import '../../core/widgets/perforated_divider.dart';
import '../../data/models/ticket_model.dart';
import '../../routes/app_routes.dart';
import '../auth/auth_controller.dart';
import '../shared/app_bottom_nav.dart';
import 'my_tickets_controller.dart';
import 'ticket_detail.dart';

class MyTicketsView extends GetView<MyTicketsController> {
  const MyTicketsView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 10, 18, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text('Tiket Saya', style: context.display(31)),
                    ),
                    IconButton.filledTonal(
                      style: IconButton.styleFrom(
                        backgroundColor: c.surface,
                        foregroundColor: c.brand,
                      ),
                      tooltip: 'Muat ulang tiket',
                      onPressed: () => controller.fetch(refresh: true),
                      icon: const Icon(Icons.refresh_rounded),
                    ),
                  ],
                ),
              ),
              TabBar(
                indicatorColor: c.brand,
                indicatorWeight: 4,
                dividerColor: c.border,
                labelColor: c.brand,
                unselectedLabelColor: c.muted,
                labelStyle: context.sans(16, weight: FontWeight.w700),
                tabs: const [
                  Tab(text: 'Aktif'),
                  Tab(text: 'Riwayat'),
                ],
              ),
              const Expanded(
                child: TabBarView(
                  children: [_TicketList(used: false), _TicketList(used: true)],
                ),
              ),
              AppBottomNav(
                activeIndex: 1,
                onTap: (index) {
                  if (index == 0) {
                    // Home is normally right below this route: pop back to
                    // reuse its state instead of rebuilding and refetching.
                    if (Navigator.of(context).canPop()) {
                      Navigator.of(context).pop();
                    } else {
                      Get.offAllNamed(AppRoutes.customerHome);
                    }
                  }
                  if (index == 2) controller.logout();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TicketList extends GetView<MyTicketsController> {
  const _TicketList({required this.used});
  final bool used;

  @override
  Widget build(BuildContext context) => Obx(() {
    final c = context.colors;
    if (controller.isLoading.value && controller.tickets.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    final tickets = controller.tickets.where((t) => t.isUsed == used).toList();
    final error = controller.errorMessage.value;
    final offline = controller.fromCache.value;
    final warning = controller.warning.value;
    return RefreshIndicator(
      onRefresh: () => controller.fetch(refresh: true),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        itemCount: tickets.length + 2,
        itemBuilder: (context, i) {
          if (i == 0) {
            if (!offline) return const SizedBox.shrink();
            return Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: c.warningBg,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Icon(Icons.wifi_off_rounded, color: c.warning),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Mode offline — menampilkan tiket tersimpan',
                          style: context.sans(
                            14,
                            weight: FontWeight.w700,
                            color: c.warning,
                          ),
                        ),
                        if (warning != null)
                          Text(
                            warning,
                            style: context.sans(12, color: c.warning),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }
          if (i <= tickets.length) {
            final ticket = tickets[i - 1];
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _TicketCard(
                ticket: ticket,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => TicketDetail(
                      ticket: ticket,
                      buyerName: Get.find<AuthController>().displayName,
                      onShare: () => controller.sharePdf(ticket),
                      onPrint: () => controller.printPdf(ticket),
                    ),
                  ),
                ),
              ),
            );
          }
          if (error != null) {
            return Column(
              children: [
                Text(
                  error,
                  textAlign: TextAlign.center,
                  style: context.sans(14, color: c.danger),
                ),
                OutlinedButton(
                  onPressed: controller.fetch,
                  child: const Text('Coba lagi'),
                ),
              ],
            );
          }
          if (tickets.isEmpty) {
            final dpr = MediaQuery.devicePixelRatioOf(context);
            return Column(
              children: [
                Image.asset(
                  EventArtwork.boat,
                  width: 166,
                  cacheWidth: (166 * dpr).round(),
                  excludeFromSemantics: true,
                ),
                Text(
                  used ? 'Belum ada riwayat.' : 'Belum ada tiket aktif.',
                  style: context.display(19),
                ),
                const SizedBox(height: 8),
                Text(
                  used ? 'Tiket yang sudah dipakai akan muncul di sini.' : 'Beli tiket dari katalog, lalu unggah bukti pembayaran.',
                  textAlign: TextAlign.center,
                  style: context.sans(14, color: c.muted),
                ),
              ],
            );
          }
          return used
              ? const SizedBox.shrink()
              : Text(
                  'Tunjukkan QR kepada petugas di pintu masuk.',
                  textAlign: TextAlign.center,
                  style: context.sans(13, color: c.muted),
                );
        },
      ),
    );
  });
}

class _TicketCard extends StatelessWidget {
  const _TicketCard({required this.ticket, required this.onTap});
  final TicketModel ticket;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              EventSummary(event: ticket.event),
              PerforatedDivider(
                lineColor: c.border,
                notchColor: c.surface,
                notchRadius: 0,
                height: 28,
              ),
              Row(
                children: [
                  Opacity(
                    opacity: ticket.isUsed ? .45 : 1,
                    child: TicketQR(ticket: ticket, size: 96),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: ticket.isUsed ? c.surfaceAlt : c.brandSoft,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Text(
                            ticket.isUsed ? 'Terpakai' : 'Aktif',
                            style: context.sans(
                              14,
                              color: ticket.isUsed ? c.muted : c.brand,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 15),
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                'Lihat detail',
                                style: context.sans(
                                  15,
                                  weight: FontWeight.w700,
                                  color: c.brand,
                                ),
                              ),
                            ),
                            const SizedBox(width: 5),
                            Icon(
                              Icons.arrow_forward_rounded,
                              color: c.brand,
                              size: 19,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
