import 'package:intl/intl.dart';

// Reuse formatters instead of re-parsing patterns on every card rebuild.
final _rupiahFormat = NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp ',
  decimalDigits: 0,
);
final _eventDateFormat = DateFormat(
  'EEEE, d MMMM yyyy • HH:mm',
  'id_ID',
);
final _eventDateShortFormat = DateFormat('EEE, d MMM yyyy · HH:mm', 'id_ID');
final _eventChipFormat = DateFormat('d MMM · HH:mm', 'id_ID');
final _ticketDateFormat = DateFormat('d MMM yyyy · HH:mm', 'id_ID');
final _shortDateFormat = DateFormat('d MMM yyyy', 'id_ID');
final _dateTimeFormat = DateFormat('d MMM yyyy, HH:mm', 'id_ID');

String formatRupiah(int amount) => _rupiahFormat.format(amount);

String formatEventDate(DateTime value) => _eventDateFormat.format(value);

/// Compact event date used on cards, e.g. `Min, 20 Des 2026 · 19.00`.
String formatEventDateShort(DateTime value) =>
    _eventDateShortFormat.format(value);

/// Short chip date on hero cards, e.g. `20 DES · 19.00`.
String formatEventChip(DateTime value) =>
    _eventChipFormat.format(value).toUpperCase();

/// Ticket and order metadata, e.g. `20 DES 2026 · 19.00`.
String formatTicketDate(DateTime value) =>
    _ticketDateFormat.format(value).toUpperCase();

String formatShortDate(DateTime value) => _shortDateFormat.format(value);

String formatDateTime(DateTime value) => _dateTimeFormat.format(value);
