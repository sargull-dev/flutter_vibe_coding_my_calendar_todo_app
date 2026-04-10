import 'package:equatable/equatable.dart';
import '../../domain/entities/event.dart';

abstract class CalendarState extends Equatable {
  const CalendarState();

  @override
  List<Object?> get props => [];
}

class CalendarInitial extends CalendarState {
  const CalendarInitial();
}

class CalendarLoading extends CalendarState {
  const CalendarLoading();
}

class CalendarLoaded extends CalendarState {
  final List<Event> events;
  final DateTime selectedDate;

  const CalendarLoaded({required this.events, required this.selectedDate});

  @override
  List<Object?> get props => [events, selectedDate];
}

class CalendarError extends CalendarState {
  final String message;

  const CalendarError(this.message);

  @override
  List<Object?> get props => [message];
}
