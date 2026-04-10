// =============================================================================
// task_repository_impl.dart - РЕАЛИЗАЦИЯ РЕПОЗИТОРИЯ ЗАДАЧ
// =============================================================================
// Это конкретная реализация абстрактного класса TaskRepository
// Он связывает бизнес-логику с источником данных (DataSource)
//
// Структура:
//   BLoC вызывает repository.getTasks()
//         ↓
//   TaskRepositoryImpl.getTasks() решает откуда брать данные
//         ↓
//   Вызывает taskLocalDatasource.getTasks() (работа с SQLite)
//         ↓
//   Возвращает Either<Failure, List<Task>>
//         ↓
//   BLoC обрабатывает результат и обновляет состояние

import 'package:dartz/dartz.dart'; // Either - Result type
import '../../../../core/error/failures.dart'; // Failure классы (ошибки)
import '../../domain/entities/task.dart' as entities; // Task entity
import '../../domain/repositories/task_repository.dart'; // Абстракция
import '../datasources/task_local_datasource.dart'; // Локальный источник

// =============================================================================
// TaskRepositoryImpl - РЕАЛИЗАЦИЯ РЕПОЗИТОРИЯ
// =============================================================================
// implements TaskRepository - обязывает реализовать все методы
class TaskRepositoryImpl implements TaskRepository {
  // _localDatasource - источник данных (внедряется через конструктор)
  // Пока используется только локальный источник (SQLite)
  // Позже можно добавить remoteDatasource для синхронизации с сервером
  final TaskLocalDatasource _localDatasource;

  TaskRepositoryImpl(this._localDatasource);

  // -------------------------------------------------------------------------
  // getTasks() - ПОЛУЧИТЬ ВСЕ ЗАДАЧИ
  // -------------------------------------------------------------------------
  @override
  Future<Either<Failure, List<entities.Task>>> getTasks() async {
    try {
      // Пытаемся получить данные из локального источника
      final tasks = await _localDatasource.getTasks();

      // Возвращаем Right (успех) с данными
      // Right - это конструктор Either для успешного результата
      return Right(tasks);
    } catch (e) {
      // Если произошла ошибка - возвращаем Left (неудача)
      // DatabaseFailure - тип ошибки для проблем с БД
      return Left(DatabaseFailure(e.toString()));
    }
  }

  // -------------------------------------------------------------------------
  // getTasksByDate() - ПОЛУЧИТЬ ЗАДАЧИ ЗА ДАТУ
  // -------------------------------------------------------------------------
  @override
  Future<Either<Failure, List<entities.Task>>> getTasksByDate(
    DateTime date,
  ) async {
    try {
      final tasks = await _localDatasource.getTasksByDate(date);
      return Right(tasks);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  // -------------------------------------------------------------------------
  // createTask() - СОЗДАТЬ ЗАДАЧУ
  // -------------------------------------------------------------------------
  @override
  Future<Either<Failure, entities.Task>> createTask(entities.Task task) async {
    try {
      // Вызываем datasource для вставки в БД
      await _localDatasource.insertTask(task);

      // Возвращаем созданную задачу (обычно в ней есть ID который
      // сгенерировался в момент создания)
      return Right(task);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  // -------------------------------------------------------------------------
  // updateTask() - ОБНОВИТЬ ЗАДАЧУ
  // -------------------------------------------------------------------------
  @override
  Future<Either<Failure, entities.Task>> updateTask(entities.Task task) async {
    try {
      await _localDatasource.updateTask(task);
      return Right(task);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  // -------------------------------------------------------------------------
  // deleteTask() - УДАЛИТЬ ЗАДАЧУ
  // -------------------------------------------------------------------------
  @override
  Future<Either<Failure, void>> deleteTask(String id) async {
    try {
      await _localDatasource.deleteTask(id);
      // void - возвращаем Right(null) или Right(void)
      // const Right(null) - константа для пустого значения
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  // -------------------------------------------------------------------------
  // toggleTaskCompletion() - ПЕРЕКЛЮЧИТЬ СТАТУС ВЫПОЛНЕНИЯ
  // -------------------------------------------------------------------------
  // Этот метод демонстрирует как repository может содержать бизнес-логику
  // Он не просто вызывает datasource, а выполняет операцию
  @override
  Future<Either<Failure, void>> toggleTaskCompletion(String id) async {
    try {
      // 1. Получаем задачу по ID
      final task = await _localDatasource.getTaskById(id);

      // 2. Проверяем что задача существует
      if (task == null) {
        // Если задача не найдена - возвращаем ошибку
        return const Left(DatabaseFailure('Task not found'));
      }

      // 3. Создаём новую задачу с инвертированным isCompleted
      // copyWith - иммутабельное обновление (не мутирует оригинал)
      final updatedTask = task.copyWith(
        isCompleted: !task.isCompleted, // Инверсия
        updatedAt: DateTime.now(), // Обновляем время
      );

      // 4. Сохраняем обновлённую задачу
      await _localDatasource.updateTask(updatedTask);

      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }
}

// =============================================================================
// АРХИТЕКТУРА ВЗАИМОДЕЙСТВИЯ
// =============================================================================
//
//  UI (Widget)                        Storage (SQLite)
//      ↓                                    ↑
//      | context.read<BLoC>.add(event)      |
//      ↓                                    |
//  BLoC (Bloc)                     DataSource (Local)
//      ↓                                    |
//      | repository.method()                |
//      ↓                                    |
//  Repository (Impl) <- - - - - - - - - - -┘
//
// Поток данных при чтении:
//   1. Widget вызывает context.read<TaskBloc>().add(LoadTasks())
//   2. TaskBloc вызывает repository.getTasks()
//   3. TaskRepositoryImpl.getTasks() вызывает localDatasource.getTasks()
//   4. TaskLocalDatasourceImpl обращается к SQLite через DatabaseHelper
//   5. SQLite возвращает данные
//   6. DataSource преобразует Map в Task entity
//   7. Repository оборачивает в Either и возвращает
//   8. BLoC обрабатывает Either и вызывает emit(TaskLoaded)
//   9. BlocBuilder перерисовывает Widget
//
// Поток данных при записи (toggle completion):
//   1. Widget: Checkbox onChanged -> context.read<TaskBloc>().add(ToggleTaskCompletion(id))
//   2. TaskBloc -> repository.toggleTaskCompletion(id)
//   3. Repository: getTask -> copyWith(isCompleted: !isCompleted) -> updateTask
//   4. DataSource: UPDATE tasks SET is_completed = ? ...
//   5. Repository: return Right(null)
//   6. TaskBloc: add(LoadTasks()) - перезагружаем список
//   7. UI обновляется с новым статусом
