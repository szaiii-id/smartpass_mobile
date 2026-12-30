import 'dart:async';

import '../../core/network/api_exception.dart';
import '../models/api_results.dart';
import '../models/ticket_model.dart';
import '../providers/api_provider.dart';
import '../providers/local_ticket_provider.dart';

class TicketFetchResult {
  const TicketFetchResult({
    required this.tickets,
    required this.fromCache,
    this.warning,
  });

  final List<TicketModel> tickets;
  final bool fromCache;
  final String? warning;
}

class TicketRepository {
  TicketRepository({ApiProvider? api, LocalTicketProvider? local})
    : _api = api ?? HttpApiProvider(),
      _local = local ?? LocalTicketProvider();

  final ApiProvider _api;
  final LocalTicketProvider _local;
  Future<void>? _pendingCacheWrite;

  /// Online-first: refresh the cache after every successful call. If the
  /// network is unavailable, fall back to the last cached wallet for this
  /// user.
  Future<TicketFetchResult> fetchMyTickets(int userId) async {
    try {
      final tickets = await _api.getMyTickets();
      // The encrypted cache write is secondary: never hold the ticket list
      // behind SQLCipher key lookup/open on first use. If a later fetch falls
      // back to cache, it awaits this pending write first.
      unawaited(_writeCache(userId, tickets));
      return TicketFetchResult(tickets: tickets, fromCache: false);
    } on ApiException catch (error) {
      final pending = _pendingCacheWrite;
      if (pending != null) {
        try {
          await pending;
        } catch (_) {}
      }
      List<TicketModel> cached = const [];
      try {
        cached = await _local.getTickets(userId);
      } catch (_) {}
      if (cached.isNotEmpty) {
        return TicketFetchResult(
          tickets: cached,
          fromCache: true,
          warning: error.message,
        );
      }
      rethrow;
    }
  }

  Future<void> _writeCache(int userId, List<TicketModel> tickets) async {
    final write = () async {
      try {
        await _local.replaceTickets(userId, tickets);
      } catch (_) {
        // A local cache failure must not hide a successful network response.
      }
    }();
    _pendingCacheWrite = write;
    try {
      await write;
    } finally {
      if (identical(_pendingCacheWrite, write)) _pendingCacheWrite = null;
    }
  }

  Future<List<TicketModel>> getCachedTickets(int userId) =>
      _local.getTickets(userId);

  Future<ValidationResult> validateTicket(String ticketCode) =>
      _api.validateTicket(ticketCode);

  Future<void> clearCache() => _local.clearAll();
}
