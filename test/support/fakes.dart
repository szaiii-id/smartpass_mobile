import 'package:smartpass_mobile/app/core/network/api_exception.dart';
import 'package:smartpass_mobile/app/core/storage/secure_storage.dart';
import 'package:smartpass_mobile/app/data/models/api_results.dart';
import 'package:smartpass_mobile/app/data/models/event_model.dart';
import 'package:smartpass_mobile/app/data/models/order_model.dart';
import 'package:smartpass_mobile/app/data/models/ticket_model.dart';
import 'package:smartpass_mobile/app/data/models/user_model.dart';
import 'package:smartpass_mobile/app/data/providers/api_provider.dart';

class FakeSessionStorage implements SessionStorage {
  String? storedToken;
  int? storedUserId;
  String? storedRole;
  String? storedName;
  String? storedEmail;

  @override
  Future<void> saveSession({
    required String token,
    required int userId,
    required String role,
    required String name,
    required String email,
  }) async {
    storedToken = token;
    storedUserId = userId;
    storedRole = role;
    storedName = name;
    storedEmail = email;
  }

  @override
  Future<String?> get token async => storedToken;

  @override
  Future<int?> get userId async => storedUserId;

  @override
  Future<String?> get role async => storedRole;

  @override
  Future<String?> get userName async => storedName;

  @override
  Future<String?> get userEmail async => storedEmail;

  @override
  Future<void> clear() async {
    storedToken = null;
    storedUserId = null;
    storedRole = null;
    storedName = null;
    storedEmail = null;
  }
}

class FakeApiProvider implements ApiProvider {
  LoginResult? loginResult;
  ApiException? loginError;
  ValidationResult? validationResult;
  ApiException? validationError;
  List<EventModel> events = const [];
  List<TicketModel> tickets = const [];
  ApiException? ticketsError;
  OrderModel? createdOrder;
  PayResult? payResult;
  ApiException? payError;
  int loginCalls = 0;
  int logoutCalls = 0;

  String? lastSearch;

  @override
  Future<LoginResult> login(String email, String password) async {
    loginCalls++;
    if (loginError != null) throw loginError!;
    return loginResult!;
  }

  @override
  Future<void> logout() async {
    logoutCalls++;
  }

  @override
  Future<List<EventModel>> getEvents({String? search}) async {
    lastSearch = search;
    return events;
  }

  @override
  Future<OrderModel> createOrder({
    required int eventId,
    required int quantity,
  }) async {
    return createdOrder!;
  }

  @override
  Future<PayResult> payOrder({
    required int orderId,
    required String filePath,
    void Function(int sent, int total)? onProgress,
  }) async {
    onProgress?.call(1, 1);
    if (payError != null) throw payError!;
    return payResult!;
  }

  @override
  Future<List<TicketModel>> getMyTickets() async {
    if (ticketsError != null) throw ticketsError!;
    return tickets;
  }

  @override
  Future<ValidationResult> validateTicket(String ticketCode) async {
    if (validationError != null) throw validationError!;
    return validationResult!;
  }
}

UserModel demoCustomer() => const UserModel(
  id: 1,
  name: 'Customer Demo',
  email: 'customer@smartpass.id',
  role: 'customer',
);

UserModel demoOfficer() => const UserModel(
  id: 2,
  name: 'Officer Demo',
  email: 'officer@smartpass.id',
  role: 'officer',
);

UserModel demoAdmin() => const UserModel(
  id: 3,
  name: 'Admin SmartPass',
  email: 'admin@smartpass.id',
  role: 'admin',
);
