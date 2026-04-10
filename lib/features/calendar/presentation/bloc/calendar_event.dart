import 'package:equatable/equatable.dart';
import '../../domain/entities/event.dart';

abstract class CalendarEvent extends Equatable {
  const CalendarEvent();

  @override
  List<Object?> get props => [];
}

class LoadEvents extends CalendarEvent {
  const LoadEvents();
}

class LoadEventsByDate extends CalendarEvent {
  final DateTime date;
  const LoadEventsByDate(this.date);

  @override
  List<Object?> get props => [date];
}

class CreateEvent extends CalendarEvent {
  final Event event;
  const CreateEvent(this.event);

  @override
  List<Object?> get props => [event];
}

class UpdateEvent extends CalendarEvent {
  final Event event;
  const UpdateEvent(this.event);

  @override
  List<Object?> get props => [event];
}

class DeleteEvent extends CalendarEvent {
  final String id;
  const DeleteEvent(this.id);

  @override
  List<Object?> get props => [id];
}

class SyncEvents extends CalendarEvent {
  const SyncEvents();
}
