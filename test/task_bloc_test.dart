import 'package:flutter_test/flutter_test.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dartz/dartz.dart';
import 'package:calendar_todo_app/core/error/failures.dart';
import 'package:calendar_todo_app/features/tasks/domain/entities/task.dart'
    as entities;
import 'package:calendar_todo_app/features/tasks/domain/repositories/task_repository.dart';
import 'package:calendar_todo_app/features/tasks/presentation/bloc/task_bloc.dart';
import 'package:calendar_todo_app/features/tasks/presentation/bloc/task_event.dart';
import 'package:calendar_todo_app/features/tasks/presentation/bloc/task_state.dart';

class MockTaskRepository extends Mock implements TaskRepository {}

void main() {
  late TaskBloc taskBloc;
  late MockTaskRepository mockRepository;

  final testTask = entities.Task(
    id: '1',
    title: 'Test Task',
    isCompleted: false,
    isSynced: false,
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
  );

  setUpAll(() {
    registerFallbackValue(testTask);
  });

  setUp(() {
    mockRepository = MockTaskRepository();
    taskBloc = TaskBloc(mockRepository);
  });

  tearDown(() {
    taskBloc.close();
  });

  group('TaskBloc', () {
    test('initial state is TaskInitial', () {
      expect(taskBloc.state, const TaskInitial());
    });

    blocTest<TaskBloc, TaskState>(
      'emits [TaskLoading, TaskLoaded] when LoadTasks succeeds',
      build: () {
        when(
          () => mockRepository.getTasks(),
        ).thenAnswer((_) async => Right([testTask]));
        return taskBloc;
      },
      act: (bloc) => bloc.add(const LoadTasks()),
      expect: () => [
        const TaskLoading(),
        isA<TaskLoaded>().having(
          (state) => state.tasks.length,
          'tasks length',
          1,
        ),
      ],
    );

    blocTest<TaskBloc, TaskState>(
      'emits [TaskLoading, TaskError] when LoadTasks fails',
      build: () {
        when(
          () => mockRepository.getTasks(),
        ).thenAnswer((_) async => const Left(DatabaseFailure('Error')));
        return taskBloc;
      },
      act: (bloc) => bloc.add(const LoadTasks()),
      expect: () => [const TaskLoading(), const TaskError('Error')],
    );

    blocTest<TaskBloc, TaskState>(
      'creates task and reloads',
      build: () {
        when(
          () => mockRepository.createTask(any()),
        ).thenAnswer((_) async => Right(testTask));
        when(
          () => mockRepository.getTasks(),
        ).thenAnswer((_) async => Right([testTask]));
        return taskBloc;
      },
      act: (bloc) => bloc.add(CreateTask(testTask)),
      verify: (_) {
        verify(() => mockRepository.createTask(any())).called(1);
      },
    );

    blocTest<TaskBloc, TaskState>(
      'toggles task completion',
      build: () {
        when(
          () => mockRepository.toggleTaskCompletion('1'),
        ).thenAnswer((_) async => const Right(null));
        when(
          () => mockRepository.getTasks(),
        ).thenAnswer((_) async => Right([testTask]));
        return taskBloc;
      },
      act: (bloc) => bloc.add(const ToggleTaskCompletion('1')),
      verify: (_) {
        verify(() => mockRepository.toggleTaskCompletion('1')).called(1);
      },
    );
  });
}
