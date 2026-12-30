import 'dart:async';

import '../../core/network/dio_client.dart';
import '../models/event_model.dart';
import '../providers/api_provider.dart';

class EventRepository {
  EventRepository({ApiProvider? api}) : _api = api ?? HttpApiProvider();

  final ApiProvider _api;

  static const _freshWindow = Duration(seconds: 30);

  List<EventModel>? _cachedEvents;
  DateTime? _cachedAt;
  String? _cachedBaseUrl;
  Future<void>? _prefetching;

  /// Catalog snapshot kept in memory for instant repeat navigation and
  /// prefetch during the splash animation. Only used when it belongs to the
  /// current backend origin.
  List<EventModel>? get cachedEvents {
    if (_cachedEvents == null) return null;
    if (_cachedBaseUrl != DioClient.instance.baseUrl) {
      _cachedEvents = null;
      _cachedAt = null;
      _cachedBaseUrl = null;
      return null;
    }
    return _cachedEvents;
  }

  bool get hasFreshCache {
    final at = _cachedAt;
    return cachedEvents != null &&
        at != null &&
        DateTime.now().difference(at) < _freshWindow;
  }

  Future<List<EventModel>> getEvents({String? search}) async {
    final result = await _api.getEvents(search: search);
    final hasQuery = search != null && search.trim().isNotEmpty;
    if (!hasQuery) {
      _cachedEvents = result;
      _cachedAt = DateTime.now();
      _cachedBaseUrl = DioClient.instance.baseUrl;
    }
    return result;
  }

  /// Warms the catalog while the splash animation plays so the home screen can
  /// render real events immediately instead of a skeleton + second wait.
  Future<void> prefetch() {
    if (hasFreshCache) return Future.value();
    return _prefetching ??= getEvents().then<void>((_) {}).whenComplete(
      () => _prefetching = null,
    );
  }

  void clearCache() {
    _cachedEvents = null;
    _cachedAt = null;
    _cachedBaseUrl = null;
  }
}
