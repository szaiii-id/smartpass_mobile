import '../models/event_model.dart';
import '../providers/api_provider.dart';

class EventRepository {
  EventRepository({ApiProvider? api}) : _api = api ?? HttpApiProvider();

  final ApiProvider _api;

  Future<List<EventModel>> getEvents({String? search}) =>
      _api.getEvents(search: search);
}
