import 'package:flutter/material.dart';

import '../../data/models/event_model.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

abstract final class EventArtwork {
  static const logo = 'assets/illustrations/smartpass.png';
  static const login = 'assets/illustrations/masuk.png';
  static const river = 'assets/illustrations/jembatan.png';
  static const boat = 'assets/illustrations/klotok.png';

  static String coverFor(String title) {
    final t = title.toLowerCase();
    if (t.contains('konser') || t.contains('musik')) {
      return 'assets/illustrations/konser.png';
    }
    if (t.contains('kuliner')) return 'assets/illustrations/kuliner.png';
    if (t.contains('seni') ||
        t.contains('pameran') ||
        t.contains('sasirangan')) {
      return 'assets/illustrations/sasirangan.png';
    }
    if (t.contains('teater') || t.contains('tradisional')) {
      return 'assets/illustrations/theater_cover.png';
    }
    if (t.contains('foto') || t.contains('workshop')) {
      return 'assets/illustrations/photo_cover.png';
    }
    return river;
  }
}

class EventCover extends StatelessWidget {
  const EventCover({super.key, required this.title, this.size = 72});

  final String title;
  final double size;

  @override
  Widget build(BuildContext context) {
    final physical = (size * MediaQuery.devicePixelRatioOf(context)).ceil();
    return ClipRRect(
      borderRadius: BorderRadius.circular(15),
      child: Image.asset(
        EventArtwork.coverFor(title),
        width: size,
        height: size,
        // Decode at display resolution instead of the multi-megapixel source.
        cacheHeight: physical,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
      ),
    );
  }
}

/// Event identity shared by the checkout, payment and ticket views.
class EventSummary extends StatelessWidget {
  const EventSummary({super.key, required this.event});

  final EventModel event;

  @override
  Widget build(BuildContext context) {
    final meta = context.sans(13, color: context.colors.muted);
    return Row(
      children: [
        EventCover(title: event.title),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                event.title,
                style: context.sans(16, weight: FontWeight.w700),
              ),
              const SizedBox(height: 5),
              Text(formatEventDateShort(event.eventDate), style: meta),
              const SizedBox(height: 3),
              Text(event.location, style: meta),
            ],
          ),
        ),
      ],
    );
  }
}
