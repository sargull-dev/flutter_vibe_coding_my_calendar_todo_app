import '../../../../core/utils/database_helper.dart';
import '../../domain/entities/event.dart';
import 'event_local_datasource.dart';

class EventLocalDatasourceImpl implements EventLocalDatasource {
  final DatabaseHelper _databaseHelper;

  EventLocalDatasourceImpl(this._databaseHelper);

  @override
  Future<List<Event>> getEvents() async {
    final db = await _databaseHelper.database;
    final maps = await db.query('events', orderBy: 'date ASC');
    return maps.map((map) => _eventFromMap(map)).toList();
  }

  @override
  Future<List<Event>> getEventsByDate(DateTime date) async {
    final db = await _databaseHelper.database;
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    final maps = await db.query(
      'events',
      where: 'date >= ? AND date < ?',
      whereArgs: [
        startOfDay.millisecondsSinceEpoch,
        endOfDay.millisecondsSinceEpoch,
      ],
      orderBy: 'date ASC',
    );
    return maps.map((map) => _eventFromMap(map)).toList();
  }

  @override
  Future<Event?> getEventById(String id) async {
    final db = await _databaseHelper.database;
    final maps = await db.query('events', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return _eventFromMap(maps.first);
  }

  @override
  Future<void> insertEvent(Event event) async {
    final db = await _databaseHelper.database;
    await db.insert('events', _eventToMap(event));
  }

  @override
  Future<void> updateEvent(Event event) async {
    final db = await _databaseHelper.database;
    await db.update(
      'events',
      _eventToMap(event),
      where: 'id = ?',
      whereArgs: [event.id],
    );
  }

  @override
  Future<void> deleteEvent(String id) async {
    final db = await _databaseHelper.database;
    await db.delete('events', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<List<Event>> getUnsyncedEvents() async {
    final db = await _databaseHelper.database;
    final maps = await db.query(
      'events',
      where: 'is_synced = ?',
      whereArgs: [0],
    );
    return maps.map((map) => _eventFromMap(map)).toList();
  }

  Event _eventFromMap(Map<String, dynamic> map) {
    return Event(
      id: map['id'] as String,
      title: map['title'] as String,
      date: DateTime.fromMillisecondsSinceEpoch(map['date'] as int),
      description: map['description'] as String?,
      calendarId: map['calendar_id'] as String?,
      googleEventId: map['google_event_id'] as String?,
      appleEventId: map['apple_event_id'] as String?,
      isSynced: (map['is_synced'] as int) == 1,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at'] as int),
    );
  }

  Map<String, dynamic> _eventToMap(Event event) {
    return {
      'id': event.id,
      'title': event.title,
      'date': event.date.millisecondsSinceEpoch,
      'description': event.description,
      'calendar_id': event.calendarId,
      'google_event_id': event.googleEventId,
      'apple_event_id': event.appleEventId,
      'is_synced': event.isSynced ? 1 : 0,
      'created_at': event.createdAt.millisecondsSinceEpoch,
      'updated_at': event.updatedAt.millisecondsSinceEpoch,
    };
  }
}
