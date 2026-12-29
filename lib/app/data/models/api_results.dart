import 'user_model.dart';

class LoginResult {
  const LoginResult({required this.token, required this.user});

  final String token;
  final UserModel user;
}

class TicketBrief {
  const TicketBrief({
    required this.id,
    required this.ticketCode,
    required this.status,
  });

  final int id;
  final String ticketCode;
  final String status;

  factory TicketBrief.fromJson(Map<String, dynamic> json) => TicketBrief(
    id: (json['id'] as num?)?.toInt() ?? 0,
    ticketCode: json['ticket_code']?.toString() ?? '',
    status: json['status']?.toString() ?? 'paid',
  );
}

class PayResult {
  const PayResult({
    required this.orderId,
    required this.status,
    required this.tickets,
  });

  final int orderId;
  final String status;
  final List<TicketBrief> tickets;
}

class ValidationResult {
  const ValidationResult({
    required this.valid,
    required this.message,
    this.buyerName,
    this.eventTitle,
    this.checkedInAt,
    this.usedAt,
  });

  final bool valid;
  final String message;
  final String? buyerName;
  final String? eventTitle;
  final String? checkedInAt;
  final String? usedAt;

  factory ValidationResult.fromJson(Map<String, dynamic> json) {
    return ValidationResult(
      valid: json['valid'] == true,
      message: json['message']?.toString() ?? '',
      buyerName: json['buyer_name']?.toString(),
      eventTitle: json['event_title']?.toString(),
      checkedInAt: json['checked_in_at']?.toString(),
      usedAt: json['used_at']?.toString(),
    );
  }
}
