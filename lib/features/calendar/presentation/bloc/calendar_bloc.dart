import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/calendar_repository.dart';
import 'calendar_event.dart';
import 'calendar_state.dart';

class CalendarBloc extends Bloc<CalendarEvent, CalendarState> {
  final CalendarRepository _repository;

  CalendarBloc(this._repository) : super(const CalendarInitial()) {
    on<LoadEvents>(_onLoadEvents);
    on<LoadEventsByDate>(_onLoadEventsByDate);
    on<CreateEvent>(_onCreateEvent);
    on<UpdateEvent>(_onUpdateEvent);
    on<DeleteEvent>(_onDeleteEvent);
    on<SyncEvents>(_onSyncEvents);
  }

  Future<void> _onLoadEvents(
    LoadEvents event,
    Emitter<CalendarState> emit,
  ) async {
    emit(const CalendarLoading());
    final result = await _repository.getEvents();
    result.fold(
      (failure) => emit(CalendarError(failure.message)),
      (events) =>
          emit(CalendarLoaded(events: events, selectedDate: DateTime.now())),
    );
  }

  Future<void> _onLoadEventsByDate(
    LoadEventsByDate event,
    Emitter<CalendarState> emit,
  ) async {
    emit(const CalendarLoading());
    final result = await _repository.getEventsByDate(event.date);
    result.fold(
      (failure) => emit(CalendarError(failure.message)),
      (events) =>
          emit(CalendarLoaded(events: events, selectedDate: event.date)),
    );
  }

  Future<void> _onCreateEvent(
    CreateEvent event,
    Emitter<CalendarState> emit,
  ) async {
    await _repository.createEvent(event.event);
    add(const LoadEvents());
  }

  Future<void> _onUpdateEvent(
    UpdateEvent event,
    Emitter<CalendarState> emit,
  ) async {
    await _repository.updateEvent(event.event);
    add(const LoadEvents());
  }

  Future<void> _onDeleteEvent(
    DeleteEvent event,
    Emitter<CalendarState> emit,
  ) async {
    await _repository.deleteEvent(event.id);
    add(const LoadEvents());
  }

  Future<void> _onSyncEvents(
    SyncEvents event,
    Emitter<CalendarState> emit,
  ) async {
    await _repository.syncEvents();
    add(const LoadEvents());
  }
}
