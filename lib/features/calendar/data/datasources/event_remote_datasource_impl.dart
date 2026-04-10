import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/entities/event.dart';
import 'event_remote_datasource.dart';

class EventRemoteDatasourceImpl implements EventRemoteDatasource {
  final SupabaseClient _supabaseClient;

  EventRemoteDatasourceImpl(this._supabaseClient);

  @override
  Future<List<Event>> getRemoteEvents() async {
    final response = await _supabaseClient.from('events').select();
    return (response as List).map((json) => _eventFromJson(json)).toList();
  }

  @override
  Future<Event> createRemoteEvent(Event event) async {
    final response = await _supabaseClient
        .from('events')
        .insert(_eventToJson(event));
    return _eventFromJson(response.first);
  }

  @override
  Future<Event> updateRemoteEvent(Event event) async {
    await _supabaseClient
        .from('events')
        .update(_eventToJson(event))
        .eq('id', event.id);
    return event;
  }

  @override
  Future<void> deleteRemoteEvent(String id) async {
    await _supabaseClient.from('events').delete().eq('id', id);
  }

  Event _eventFromJson(Map<String, dynamic> json) {
    return Event(
      id: json['id'] as String,
      title: json['title'] as String,
      date: DateTime.parse(json['date'] as String),
      description: json['description'] as String?,
      calendarId: json['calendar_id'] as String?,
      googleEventId: json['google_event_id'] as String?,
      appleEventId: json['apple_event_id'] as String?,
      isSynced: json['is_synced'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> _eventToJson(Event event) {
    return {
      'id': event.id,
      'title': event.title,
      'date': event.date.toIso8601String(),
      'description': event.description,
      'calendar_id': event.calendarId,
      'google_event_id': event.googleEventId,
      'apple_event_id': event.appleEventId,
      'is_synced': event.isSynced,
      'created_at': event.createdAt.toIso8601String(),
      'updated_at': event.updatedAt.toIso8601String(),
    };
  }
}
