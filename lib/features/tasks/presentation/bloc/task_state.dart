// =============================================================================
// task_state.dart - СОСТОЯНИЯ BLoC ЗАДАЧ
// =============================================================================
// Этот файл описывает ВСЕ возможные состояния (states) в которых
// может находиться TaskBloc
//
// Аналогия с React Redux:
// - TaskState =Reducer State= Union всех возможных состояний
// - TaskInitial, TaskLoading, TaskLoaded, TaskError = варианты состояния
// - В Redux мы бы использовали discriminated union или if/else
//
// Структура:
//   state = TaskInitial | TaskLoading | TaskLoaded | TaskError
//
// Каждое состояние - это отдельный класс (помогает TypeScript/Flutter
// различать состояния на этапе компиляции)

import 'package:equatable/equatable.dart'; // Для сравнения объектов
import '../../domain/entities/task.dart'; // Entity Task

// =============================================================================
// TaskState - БАЗОВЫЙ КЛАСС ДЛЯ ВСЕХ СОСТОЯНИЙ
// =============================================================================
// abstract class - нельзя создать напрямую, только наследовать
// Каждый наследник - отдельное возможное состояние приложения
abstract class TaskState extends Equatable {
  const TaskState();

  @override
  List<Object?> get props => [];
}

// =============================================================================
// TaskInitial - НАЧАЛЬНОЕ СОСТОЯНИЕ
// =============================================================================
// Состояние при первом запуске приложения, до загрузки данных
// Это как initialState в Redux: { status: 'idle' }
class TaskInitial extends TaskState {
  const TaskInitial();
}

// =============================================================================
// TaskLoading - СОСТОЯНИЕ ЗАГРУЗКИ
// =============================================================================
// Задачи загружаются из базы данных
// В этом состоянии UI должен показать спиннер (индикатор загрузки)
class TaskLoading extends TaskState {
  const TaskLoading();
}

// =============================================================================
// TaskLoaded - СОСТОЯНИЕ УСПЕХА (ДАННЫЕ ЗАГРУЖЕНЫ)
// =============================================================================
// Задачи успешно загружены и готовы к отображению
// Это основное рабочее состояние
class TaskLoaded extends TaskState {
  // tasks - список задач для отображения
  final List<Task> tasks;

  // selectedDate - дата выбранная в календаре
  // Нужна чтобы передать обратно в UI для подсветки
  final DateTime selectedDate;

  // required this.tasks - именованный параметр обязателен
  const TaskLoaded({
    required this.tasks, // Обязательный параметр
    required this.selectedDate, // Обязательный параметр
  });

  // Сравниваем по tasks и selectedDate
  // Если изменились - Flutter перерисует виджет
  @override
  List<Object?> get props => [tasks, selectedDate];
}

// =============================================================================
// TaskError - СОСТОЯНИЕ ОШИБКИ
// =============================================================================
// При загрузке данных произошла ошибка
// message - текст ошибки для отображения пользователю
class TaskError extends TaskState {
  final String message;

  const TaskError(this.message);

  @override
  List<Object?> get props => [message];
}

// =============================================================================
// КАК ИСПОЛЬЗОВАТЬ СОСТОЯНИЯ В ВИДЖЕТАХ
// =============================================================================
// BlocBuilder автоматически вызывает builder() при изменении состояния
//
// return BlocBuilder<TaskBloc, TaskState>(
//   builder: (context, state) {
//     // state можно проверить через if или switch
//
//     // Вариант 1: Проверка через if
//     if (state is TaskLoading) {
//       return CircularProgressIndicator();
//     }
//
//     if (state is TaskLoaded) {
//       // Здесь у нас есть доступ к state.tasks и state.selectedDate
//       return ListView.builder(
//         itemCount: state.tasks.length,
//         itemBuilder: (context, index) {
//           return ListTile(
//             title: Text(state.tasks[index].title),
//           );
//         },
//       );
//     }
//
//     if (state is TaskError) {
//       // Здесь у нас есть доступ к state.message
//       return Text('Ошибка: ${state.message}');
//     }
//
//     // По умолчанию (TaskInitial)
//     return SizedBox.shrink();
//   },
// );
//
// Аналогия с React:
// function TaskList({ state }) {
//   if (state.status === 'loading') {
//     return <Spinner />;
//   }
//
//   if (state.status === 'success') {
//     return <List tasks={state.tasks} />;
//   }
//
//   if (state.status === 'error') {
//     return <Error message={state.error} />;
//   }
// }
//
// ВАЖНО: Порядок проверки имеет значение!
// Всегда проверяйте TaskLoading ПЕРЕД TaskLoaded
// потому что TaskLoaded тоже может содержать поле tasks (пустой)
// =============================================================================

// =============================================================================
// ДОПОЛНИТЕЛЬНЫЕ ПРИМЕРЫ: РАСШИРЕННЫЕ СОСТОЯНИЯ
// =============================================================================
// При необходимости можно добавить дополнительные состояния:
//
// class TaskCreating extends TaskState {
//   const TaskCreating();
// }
//
// class TaskDeleting extends TaskState {
//   final String taskId;
//   const TaskDeleting(this.taskId);
// }
//
// class TaskPartiallyLoaded extends TaskState {
//   final List<Task> tasks;
//   final List<Task> failedToLoad;  // задачи которые не загрузились
//   const TaskPartiallyLoaded({...});
// }
