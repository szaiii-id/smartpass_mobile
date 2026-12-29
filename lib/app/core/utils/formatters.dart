import 'package:intl/intl.dart';

String formatRupiah(int amount) => NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp ',
  decimalDigits: 0,
).format(amount);

String formatEventDate(DateTime value) =>
    DateFormat('EEEE, d MMMM yyyy • HH:mm', 'id_ID').format(value);

/// Compact event date used on cards, e.g. `Min, 20 Des 2026 · 19.00`.
String formatEventDateShort(DateTime value) =>
    DateFormat('EEE, d MMM yyyy · HH:mm', 'id_ID').format(value);

/// Short chip date on hero cards, e.g. `20 DES · 19.00`.
String formatEventChip(DateTime value) =>
    DateFormat('d MMM · HH:mm', 'id_ID').format(value).toUpperCase();

/// Ticket and order metadata, e.g. `20 DES 2026 · 19.00`.
String formatTicketDate(DateTime value) =>
    DateFormat('d MMM yyyy · HH:mm', 'id_ID').format(value).toUpperCase();

String formatShortDate(DateTime value) =>
    DateFormat('d MMM yyyy', 'id_ID').format(value);

String formatDateTime(DateTime value) =>
    DateFormat('d MMM yyyy, HH:mm', 'id_ID').format(value);
