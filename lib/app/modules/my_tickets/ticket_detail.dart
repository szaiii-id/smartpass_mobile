import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/event_artwork.dart';
import '../../core/widgets/perforated_divider.dart';
import '../../data/models/ticket_model.dart';

class TicketQR extends StatelessWidget {
  const TicketQR({super.key, required this.ticket, required this.size});
  final TicketModel ticket;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Hero(
      tag: 'ticket-qr-${ticket.id}',
      child: RepaintBoundary(
        child: Material(
          color: c.onInverseSurface,
          borderRadius: BorderRadius.circular(14),
          child: QrImageView(
            data: ticket.ticketCode,
            version: QrVersions.auto,
            size: size,
            padding: EdgeInsets.all(size * .10),
            eyeStyle: QrEyeStyle(eyeShape: QrEyeShape.square, color: c.qrInk),
            dataModuleStyle: QrDataModuleStyle(
              dataModuleShape: QrDataModuleShape.square,
              color: c.qrInk,
            ),
          ),
        ),
      ),
    );
  }
}

class TicketDetail extends StatelessWidget {
  const TicketDetail({
    super.key,
    required this.ticket,
    required this.buyerName,
    required this.onShare,
    required this.onPrint,
  });

  final TicketModel ticket;
  final String buyerName;
  final VoidCallback onShare;
  final VoidCallback onPrint;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final paper = AppColors.light;
    final event = ticket.event;
    final usedAt = ticket.usedAt;
    final buttonStyle = FilledButton.styleFrom(
      backgroundColor: AppColors.dark.surfaceAlt,
      foregroundColor: c.onInverseSurface,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      textStyle: context.sans(14, weight: FontWeight.w600),
    );
    return Scaffold(
      backgroundColor: c.inverseSurface,
      appBar: AppBar(
        systemOverlayStyle: SystemUiOverlayStyle.light,
        backgroundColor: c.inverseSurface,
        foregroundColor: c.onInverseSurface,
        centerTitle: true,
        title: Text(
          'E-TICKET',
          style: context.sans(
            19,
            color: c.onInverseSurface,
            weight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Bagikan tiket',
            onPressed: onShare,
            icon: const Icon(Icons.ios_share_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 530),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Container(
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          color: c.paper,
                          borderRadius: BorderRadius.circular(26),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AspectRatio(
                              aspectRatio: 2.05,
                              child: LayoutBuilder(
                                builder: (context, constraints) {
                                  final width =
                                      (constraints.maxWidth *
                                              MediaQuery.devicePixelRatioOf(
                                                context,
                                              ))
                                          .ceil();
                                  return Image.asset(
                                    EventArtwork.coverFor(event.title),
                                    cacheWidth: width,
                                    fit: BoxFit.cover,
                                    excludeFromSemantics: true,
                                  );
                                },
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    event.title,
                                    style: context.display(
                                      23,
                                      color: paper.ink,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    formatEventDateShort(event.eventDate),
                                    style: context.sans(15, color: paper.muted),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    event.location,
                                    style: context.sans(15, color: paper.muted),
                                  ),
                                ],
                              ),
                            ),
                            PerforatedDivider(
                              lineColor: paper.border,
                              notchColor: c.inverseSurface,
                              height: 28,
                              notchRadius: 14,
                            ),
                            Center(child: TicketQR(ticket: ticket, size: 220)),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                              child: Column(
                                children: [
                                  SelectableText(
                                    ticket.ticketCode,
                                    textAlign: TextAlign.center,
                                    style: context.mono(12, color: paper.ink),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    buyerName,
                                    textAlign: TextAlign.center,
                                    style: context.sans(
                                      15,
                                      weight: FontWeight.w700,
                                      color: paper.ink,
                                    ),
                                  ),
                                  Text(
                                    ticket.isUsed
                                        ? (usedAt == null
                                              ? 'Sudah digunakan'
                                              : 'Dipakai ${formatDateTime(usedAt)}')
                                        : 'Aktif • Berlaku untuk 1 orang',
                                    textAlign: TextAlign.center,
                                    style: context.sans(
                                      14,
                                      color: ticket.isUsed
                                          ? paper.danger
                                          : paper.brand,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: onPrint,
                          style: buttonStyle,
                          icon: const Icon(Icons.print_outlined, size: 18),
                          label: const Text('Cetak / simpan'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: onShare,
                          style: buttonStyle,
                          icon: const Icon(Icons.ios_share_rounded, size: 18),
                          label: const Text('Bagikan PDF'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
