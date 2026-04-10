import '../../domain/entities/event.dart';

abstract class EventLocalDatasource {
  Future<List<Event>> getEvents();
  Future<List<Event>> getEventsByDate(DateTime date);
  Future<Event?> getEventById(String id);
  Future<void> insertEvent(Event event);
  Future<void> updateEvent(Event event);
  Future<void> deleteEvent(String id);
  Future<List<Event>> getUnsyncedEvents();
}
