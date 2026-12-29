import '../models/api_results.dart';
import '../models/order_model.dart';
import '../providers/api_provider.dart';

class OrderRepository {
  OrderRepository({ApiProvider? api}) : _api = api ?? HttpApiProvider();

  final ApiProvider _api;

  Future<OrderModel> createOrder({
    required int eventId,
    required int quantity,
  }) => _api.createOrder(eventId: eventId, quantity: quantity);

  Future<PayResult> payOrder({
    required int orderId,
    required String filePath,
    void Function(int sent, int total)? onProgress,
  }) => _api.payOrder(
    orderId: orderId,
    filePath: filePath,
    onProgress: onProgress,
  );
}
