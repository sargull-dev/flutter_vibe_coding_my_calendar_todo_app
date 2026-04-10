import '../../domain/entities/event.dart';

abstract class EventRemoteDatasource {
  Future<List<Event>> getRemoteEvents();
  Future<Event> createRemoteEvent(Event event);
  Future<Event> updateRemoteEvent(Event event);
  Future<void> deleteRemoteEvent(String id);
}
