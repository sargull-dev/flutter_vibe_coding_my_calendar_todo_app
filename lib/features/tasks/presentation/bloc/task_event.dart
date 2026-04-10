// =============================================================================
// task_event.dart - СОБЫТИЯ ДЛЯ BLoC ЗАДАЧ
// =============================================================================
// Этот файл описывает ВСЕ возможные события (actions) которые может
// обработать TaskBloc
//
// Аналогия с React Redux:
// - Каждый класс Event = Action Type + Action Creator (объединены)
// - В Redux мы бы написали:
//     const LOAD_TASKS = 'LOAD_TASKS';
//     const loadTasks = () => ({ type: LOAD_TASKS });
//   В Flutter BLoC:
//     class LoadTasks extends TaskEvent { const LoadTasks(); }
//
// Разница:
// - Redux action - это объект с type и payload
// - BLoC event - это класс с полями (props) как payload

import 'package:equatable/equatable.dart'; // Для сравнения объектов
import '../../domain/entities/task.dart'; // Entity Task (бизнес-объект)

// =============================================================================
// TaskEvent - БАЗОВЫЙ КЛАСС ДЛЯ ВСЕХ СОБЫТИЙ
// =============================================================================
// abstract class - нельзя создать напрямую, только наследовать
// Equatable - автоматически генерирует == и hashCode
// Без него два объекта с одинаковыми данными будут НЕ равны
// С ним - два объекта с одинаковыми props будут равны
abstract class TaskEvent extends Equatable {
  const TaskEvent();

  // props - список полей для сравнения
  // Если props одинаковые у двух событий - они равны
  // Это используется для оптимизации (не перерисовывать если не изменилось)
  @override
  List<Object?> get props => [];
}

// =============================================================================
// LoadTasks - ЗАГРУЗИТЬ ВСЕ ЗАДАЧИ
// =============================================================================
// Это событие отправляется когда нужно показать ВСЕ задачи
// (например, при открытии страницы или после авторизации)
class LoadTasks extends TaskEvent {
  // const конструктор - оптимизация (создаётся один раз)
  const LoadTasks();

  // props пустой - значит все LoadTasks равны между собой
  // (нет параметров которые влияют на логику)
}

// =============================================================================
// LoadTasksByDate - ЗАГРУЗИТЬ ЗАДАЧИ ЗА КОНКРЕТНУЮ ДАТУ
// =============================================================================
// Это событие отправляется когда пользователь выбирает день в календаре
// Нам нужно показать только задачи на этот день
class LoadTasksByDate extends TaskEvent {
  // final - значение нельзя изменить после создания (immutable)
  final DateTime date;

  const LoadTasksByDate(this.date);

  // date - единственное что влияет на логику
  @override
  List<Object?> get props => [date];
}

// =============================================================================
// CreateTask - СОЗДАТЬ НОВУЮ ЗАДАЧУ
// =============================================================================
// Это событие отправляется когда пользователь заполняет форму
// и нажимает кнопку "Добавить"
class CreateTask extends TaskEvent {
  // task - объект задачи которую нужно создать
  // Содержит: title, dueDate и другие поля
  final Task task;

  const CreateTask(this.task);

  // События равны если у них одинаковые task
  @override
  List<Object?> get props => [task];
}

// =============================================================================
// UpdateTask - ОБНОВИТЬ СУЩЕСТВУЮЩУЮ ЗАДАЧУ
// =============================================================================
// Это событие отправляется когда пользователь редактирует задачу
class UpdateTask extends TaskEvent {
  final Task task; // Задача с обновлёнными данными

  const UpdateTask(this.task);

  @override
  List<Object?> get props => [task];
}

// =============================================================================
// DeleteTask - УДАЛИТЬ ЗАДАЧУ
// =============================================================================
// Это событие отправляется когда пользователь нажимает кнопку "Удалить"
class DeleteTask extends TaskEvent {
  final String id; // ID задачи которую нужно удалить

  const DeleteTask(this.id);

  @override
  List<Object?> get props => [id];
}

// =============================================================================
// ToggleTaskCompletion - ПЕРЕКЛЮЧИТЬ СТАТУС ВЫПОЛНЕНИЯ
// =============================================================================
// Это событие отправляется когда пользователь нажимает на чекбокс
// Оно инвертирует isCompleted: true <-> false
class ToggleTaskCompletion extends TaskEvent {
  final String id; // ID задачи которую нужно пометить/размаркировать

  const ToggleTaskCompletion(this.id);

  @override
  List<Object?> get props => [id];
}

// =============================================================================
// ПРИМЕРЫ ИСПОЛЬЗОВАНИЯ
// =============================================================================
// В виджете (Flutter):
//   // Загрузить все задачи
//   context.read<TaskBloc>().add(const LoadTasks());
//
//   // Загрузить задачи за сегодня
//   context.read<TaskBloc>().add(LoadTasksByDate(DateTime.now()));
//
//   // Создать новую задачу
//   final task = Task(
//     id: '1',
//     title: 'Новая задача',
//     isCompleted: false,
//     dueDate: DateTime.now(),
//     isSynced: false,
//     createdAt: DateTime.now(),
//     updatedAt: DateTime.now(),
//   );
//   context.read<TaskBloc>().add(CreateTask(task));
//
//   // Удалить задачу
//   context.read<TaskBloc>().add(const DeleteTask('123'));
//
//   // Переключить статус (чекбокс)
//   context.read<TaskBloc>().add(const ToggleTaskCompletion('123'));
//
// Аналогия с React:
//   dispatch({ type: 'LOAD_TASKS' })
//   dispatch({ type: 'LOAD_TASKS_BY_DATE', payload: { date: new Date() } })
//   dispatch({ type: 'CREATE_TASK', payload: { task: newTask } })
//   dispatch({ type: 'DELETE_TASK', payload: { id: '123' } })
//   dispatch({ type: 'TOGGLE_TASK_COMPLETION', payload: { id: '123' } })
