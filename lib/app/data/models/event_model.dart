import 'package:intl/intl.dart';

class EventModel {
  const EventModel({
    required this.id,
    required this.title,
    required this.eventDate,
    required this.location,
    required this.price,
    required this.quota,
    required this.quotaRemaining,
  });

  final int id;
  final String title;
  final DateTime eventDate;
  final String location;
  final int price;
  final int quota;
  final int quotaRemaining;

  bool get isSoldOut => quotaRemaining <= 0;

  factory EventModel.fromJson(Map<String, dynamic> json) {
    return EventModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title']?.toString() ?? '-',
      eventDate: _parseDate(json['event_date']),
      location: json['location']?.toString() ?? '-',
      price: (json['price'] as num?)?.toInt() ?? 0,
      quota: (json['quota'] as num?)?.toInt() ?? 0,
      quotaRemaining: (json['quota_remaining'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'event_date': _formatDate(eventDate),
    'location': location,
    'price': price,
    'quota': quota,
    'quota_remaining': quotaRemaining,
  };

  static DateTime _parseDate(dynamic value) {
    final raw = value?.toString() ?? '';
    if (raw.isEmpty) return DateTime.fromMillisecondsSinceEpoch(0);
    return DateTime.tryParse(raw.replaceFirst(' ', 'T')) ??
        DateTime.fromMillisecondsSinceEpoch(0);
  }

  static String _formatDate(DateTime value) =>
      DateFormat('yyyy-MM-dd HH:mm:ss').format(value);
}
