import 'package:flutter_test/flutter_test.dart';
import 'package:smartpass_mobile/app/core/utils/formatters.dart';
import 'package:smartpass_mobile/app/data/models/event_model.dart';
import 'package:smartpass_mobile/app/data/models/ticket_model.dart';

void main() {
  group('EventModel', () {
    test('parses the API date format and numeric fields', () {
      final event = EventModel.fromJson({
        'id': 7,
        'title': 'Konser Musik',
        'event_date': '2026-12-20 19:00:00',
        'location': 'Banjarmasin',
        'price': 150000,
        'quota': 100,
        'quota_remaining': 85,
      });

      expect(event.id, 7);
      expect(event.title, 'Konser Musik');
      expect(event.eventDate.year, 2026);
      expect(event.eventDate.month, 12);
      expect(event.eventDate.day, 20);
      expect(event.price, 150000);
      expect(event.quotaRemaining, 85);
      expect(event.isSoldOut, isFalse);
    });
  });

  group('TicketModel', () {
    test('keeps used_at null and parses nested event', () {
      final ticket = TicketModel.fromJson({
        'id': 15,
        'ticket_code': '550e8400-e29b-41d4-a716-446655440000',
        'status': 'paid',
        'used_at': null,
        'event': {
          'id': 1,
          'title': 'Konser Musik',
          'event_date': '2026-12-20 19:00:00',
          'location': 'Banjarmasin',
        },
      });

      expect(ticket.ticketCode, '550e8400-e29b-41d4-a716-446655440000');
      expect(ticket.usedAt, isNull);
      expect(ticket.event.title, 'Konser Musik');
      expect(ticket.isPaid, isTrue);
    });
  });

  group('formatters', () {
    test('formats rupiah without decimals', () {
      expect(formatRupiah(150000), contains('150.000'));
    });
  });
}
