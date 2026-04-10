import 'package:flutter_test/flutter_test.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dartz/dartz.dart';
import 'package:calendar_todo_app/core/error/failures.dart';
import 'package:calendar_todo_app/features/calendar/domain/entities/event.dart';
import 'package:calendar_todo_app/features/calendar/domain/repositories/calendar_repository.dart';
import 'package:calendar_todo_app/features/calendar/presentation/bloc/calendar_bloc.dart';
import 'package:calendar_todo_app/features/calendar/presentation/bloc/calendar_event.dart';
import 'package:calendar_todo_app/features/calendar/presentation/bloc/calendar_state.dart';

class MockCalendarRepository extends Mock implements CalendarRepository {}

void main() {
  late CalendarBloc calendarBloc;
  late MockCalendarRepository mockRepository;

  final testEvent = Event(
    id: '1',
    title: 'Test Event',
    date: DateTime(2024, 1, 1),
    description: 'Test description',
    isSynced: false,
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
  );

  setUp(() {
    mockRepository = MockCalendarRepository();
    calendarBloc = CalendarBloc(mockRepository);
  });

  tearDown(() {
    calendarBloc.close();
  });

  group('CalendarBloc', () {
    test('initial state is CalendarInitial', () {
      expect(calendarBloc.state, const CalendarInitial());
    });

    blocTest<CalendarBloc, CalendarState>(
      'emits [CalendarLoading, CalendarLoaded] when LoadEvents succeeds',
      build: () {
        when(
          () => mockRepository.getEvents(),
        ).thenAnswer((_) async => Right([testEvent]));
        return calendarBloc;
      },
      act: (bloc) => bloc.add(const LoadEvents()),
      expect: () => [
        const CalendarLoading(),
        isA<CalendarLoaded>().having(
          (state) => state.events.length,
          'events length',
          1,
        ),
      ],
    );

    blocTest<CalendarBloc, CalendarState>(
      'emits [CalendarLoading, CalendarError] when LoadEvents fails',
      build: () {
        when(
          () => mockRepository.getEvents(),
        ).thenAnswer((_) async => const Left(DatabaseFailure('Error')));
        return calendarBloc;
      },
      act: (bloc) => bloc.add(const LoadEvents()),
      expect: () => [const CalendarLoading(), const CalendarError('Error')],
    );

    blocTest<CalendarBloc, CalendarState>(
      'calls createEvent and reloads events',
      build: () {
        when(
          () => mockRepository.createEvent(testEvent),
        ).thenAnswer((_) async => Right(testEvent));
        when(
          () => mockRepository.getEvents(),
        ).thenAnswer((_) async => Right([testEvent]));
        return calendarBloc;
      },
      act: (bloc) => bloc.add(CreateEvent(testEvent)),
      verify: (_) {
        verify(() => mockRepository.createEvent(testEvent)).called(1);
      },
    );

    blocTest<CalendarBloc, CalendarState>(
      'calls deleteEvent and reloads events',
      build: () {
        when(
          () => mockRepository.deleteEvent('1'),
        ).thenAnswer((_) async => const Right(null));
        when(
          () => mockRepository.getEvents(),
        ).thenAnswer((_) async => const Right([]));
        return calendarBloc;
      },
      act: (bloc) => bloc.add(const DeleteEvent('1')),
      verify: (_) {
        verify(() => mockRepository.deleteEvent('1')).called(1);
      },
    );
  });
}
