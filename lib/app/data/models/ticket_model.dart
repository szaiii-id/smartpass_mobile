import 'event_model.dart';

class TicketModel {
  const TicketModel({
    required this.id,
    required this.ticketCode,
    required this.status,
    required this.usedAt,
    required this.event,
  });

  final int id;
  final String ticketCode;
  final String status;
  final DateTime? usedAt;
  final EventModel event;

  bool get isPaid => status == 'paid';
  bool get isUsed => status == 'used';

  factory TicketModel.fromJson(Map<String, dynamic> json) {
    final eventJson = json['event'];
    return TicketModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      ticketCode: json['ticket_code']?.toString() ?? '',
      status: json['status']?.toString() ?? 'paid',
      usedAt: _parseDate(json['used_at']),
      event: eventJson is Map<String, dynamic>
          ? EventModel.fromJson(eventJson)
          : EventModel.fromJson(
              Map<String, dynamic>.from(eventJson as Map? ?? const {}),
            ),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'ticket_code': ticketCode,
    'status': status,
    'used_at': usedAt
        ?.toIso8601String()
        .replaceFirst('T', ' ')
        .split('.')
        .first,
    'event': event.toJson(),
  };

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    final raw = value.toString();
    if (raw.isEmpty) return null;
    return DateTime.tryParse(raw.replaceFirst(' ', 'T'));
  }
}
