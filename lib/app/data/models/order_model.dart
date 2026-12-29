class OrderModel {
  const OrderModel({
    required this.orderId,
    required this.quantity,
    required this.totalAmount,
    required this.status,
  });

  final int orderId;
  final int quantity;
  final int totalAmount;
  final String status;

  bool get isPending => status == 'pending';
  bool get isPaid => status == 'paid';

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      orderId: (json['order_id'] as num?)?.toInt() ?? 0,
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      totalAmount: (json['total_amount'] as num?)?.toInt() ?? 0,
      status: json['status']?.toString() ?? 'pending',
    );
  }
}
