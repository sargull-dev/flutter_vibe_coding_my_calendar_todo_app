import 'package:equatable/equatable.dart';

class EventModel extends Equatable {
  final String id;
  final String title;
  final DateTime date;
  final String? description;
  final String? calendarId;
  final String? googleEventId;
  final String? appleEventId;
  final bool isSynced;
  final DateTime createdAt;
  final DateTime updatedAt;

  const EventModel({
    required this.id,
    required this.title,
    required this.date,
    this.description,
    this.calendarId,
    this.googleEventId,
    this.appleEventId,
    required this.isSynced,
    required this.createdAt,
    required this.updatedAt,
  });

  factory EventModel.fromJson(Map<String, dynamic> json) {
    return EventModel(
      id: json['id'] as String,
      title: json['title'] as String,
      date: DateTime.parse(json['date'] as String),
      description: json['description'] as String?,
      calendarId: json['calendar_id'] as String?,
      googleEventId: json['google_event_id'] as String?,
      appleEventId: json['apple_event_id'] as String?,
      isSynced: json['is_synced'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'date': date.toIso8601String(),
      'description': description,
      'calendar_id': calendarId,
      'google_event_id': googleEventId,
      'apple_event_id': appleEventId,
      'is_synced': isSynced,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  EventModel copyWith({
    String? id,
    String? title,
    DateTime? date,
    String? description,
    String? calendarId,
    String? googleEventId,
    String? appleEventId,
    bool? isSynced,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return EventModel(
      id: id ?? this.id,
      title: title ?? this.title,
      date: date ?? this.date,
      description: description ?? this.description,
      calendarId: calendarId ?? this.calendarId,
      googleEventId: googleEventId ?? this.googleEventId,
      appleEventId: appleEventId ?? this.appleEventId,
      isSynced: isSynced ?? this.isSynced,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    date,
    description,
    calendarId,
    googleEventId,
    appleEventId,
    isSynced,
    createdAt,
    updatedAt,
  ];
}
