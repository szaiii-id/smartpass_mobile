import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/event_artwork.dart';
import '../../data/models/event_model.dart';

class FeaturedEventCard extends StatelessWidget {
  const FeaturedEventCard({
    super.key,
    required this.event,
    required this.onTap,
  });
  final EventModel event;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final foreground = colors.onInverseSurface;
    final media = MediaQuery.of(context);
    // The card spans the list width (horizontal padding 20 each side). Decode
    // the hero cover just above that physical size instead of the full source.
    final coverHeight =
        (((media.size.width - 40).clamp(0, double.infinity)) *
                media.devicePixelRatio)
            .ceil()
            .clamp(1, 1600);
    return Material(
      color: colors.inverseSurface,
      clipBehavior: Clip.antiAlias,
      borderRadius: BorderRadius.circular(24),
      child: Ink(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: ResizeImage(
              AssetImage(EventArtwork.coverFor(event.title)),
              height: coverHeight,
            ),
            fit: BoxFit.cover,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  colors.inverseSurface.withValues(alpha: .05),
                  colors.inverseSurface.withValues(alpha: .15),
                  colors.inverseSurface.withValues(alpha: .9),
                  colors.inverseSurface,
                ],
                stops: const [0, .28, .73, 1],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Quota(event: event, featured: true),
                const SizedBox(height: 65),
                Text(
                  event.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.display(26, height: 1.1, color: foreground),
                ),
                const SizedBox(height: 7),
                Text(
                  '${formatShortDate(event.eventDate)}  •  ${event.location}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.sans(13, color: foreground),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        formatRupiah(event.price),
                        style: context.sans(
                          19,
                          weight: FontWeight.w700,
                          color: foreground,
                        ),
                      ),
                    ),
                    if (!event.isSoldOut)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 17,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: foreground,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Text(
                          'Pesan',
                          style: context.sans(
                            14,
                            weight: FontWeight.w700,
                            color: colors.inverseSurface,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class EventCard extends StatelessWidget {
  const EventCard({super.key, required this.event, required this.onTap});
  final EventModel event;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              EventCover(title: event.title),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.sans(
                        16,
                        weight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${formatShortDate(event.eventDate)} • ${event.location}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.sans(12, color: colors.muted),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          formatRupiah(event.price),
                          style: context.sans(
                            15,
                            weight: FontWeight.w700,
                            color: colors.brand,
                          ),
                        ),
                        _Quota(event: event),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Quota extends StatelessWidget {
  const _Quota({required this.event, this.featured = false});
  final EventModel event;
  final bool featured;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final sold = event.isSoldOut;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: featured ? 14 : 9,
        vertical: featured ? 7 : 4,
      ),
      decoration: BoxDecoration(
        color: sold
            ? colors.dangerBg
            : featured
            ? colors.gold
            : colors.brandSoft,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        sold ? 'Habis' : 'Sisa ${event.quotaRemaining}',
        style: context.sans(
          featured ? 14 : 11,
          weight: FontWeight.w700,
          color: sold
              ? colors.danger
              : featured
              ? colors.inverseSurface
              : colors.brand,
        ),
      ),
    );
  }
}
