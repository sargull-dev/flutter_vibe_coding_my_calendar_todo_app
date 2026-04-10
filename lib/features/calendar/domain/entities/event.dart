import 'package:equatable/equatable.dart';

class Event extends Equatable {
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

  const Event({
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

  Event copyWith({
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
    return Event(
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
