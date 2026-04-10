// =============================================================================
// task_bloc.dart - BLoC ДЛЯ УПРАВЛЕНИЯ ЗАДАЧАМИ
// =============================================================================
// BLoC (Business Logic Component) - это паттерн управления состоянием
//
// Аналогия с React Redux:
// - Bloc похож на slice + thunk + dispatch
// - TaskEvent похож на Action Types + Action Creators
// - TaskState похож на Reducer State
// - Handler методы похожи на thunks (асинхронные операции в reducer)
//
// Структура:
// 1. TaskEvent - события (что может произойти: загрузка, создание, удаление)
// 2. TaskState - состояния (что видит пользователь: загрузка, данные, ошибка)
// 3. TaskBloc - обработчики событий (бизнес-логика)
//
// Поток данных:
//   Пользователь нажал кнопку
//         ↓
//   context.read<TaskBloc>().add(DeleteTask(id))  ← Отправляем событие
//         ↓
//   TaskBloc получает событие и вызывает _onDeleteTask()
//         ↓
//   _onDeleteTask вызывает repository.deleteTask(id)
//         ↓
//   repository вызывает datasource (работа с SQLite)
//         ↓
//   repository возвращает Either<Failure, void>
//         ↓
//   BLoC через emit() обновляет состояние
//         ↓
//   BlocBuilder в виджете перерисовывает UI с новым состоянием

import 'package:flutter_bloc/flutter_bloc.dart'; // Flutter BLoC библиотека
import '../../domain/repositories/task_repository.dart'; // Абстракция репозитория
import 'task_event.dart'; // События (нажали кнопку, загрузить данные...)
import 'task_state.dart'; // Состояния (загрузка, успех, ошибка)

// =============================================================================
// TaskBloc - КЛАСС УПРАВЛЕНИЯ СОСТОЯНИЕМ ЗАДАЧ
// =============================================================================
// extends Bloc<Event, State> - базовый класс BLoC
// - Event - тип событий которые обрабатывает BLoC
// - State - тип состояния которое публикует BLoC
class TaskBloc extends Bloc<TaskEvent, TaskState> {
  // _repository - зависимость (внедряется через конструктор)
  // Это позволяет легко тестировать (мокать репозиторий)
  final TaskRepository _repository;

  // -------------------------------------------------------------------------
  // КОНСТРУКТОР - РЕГИСТРАЦИЯ ОБРАБОТЧИКОВ СОБЫТИЙ
  // -------------------------------------------------------------------------
  // super(const TaskInitial()) - вызываем конструктор базового класса
  // с начальным состоянием TaskInitial
  //
  // on<Event> - регистрируем обработчик для каждого типа события
  // Это как switch-case в reducer:
  //   case 'LOAD_TASKS': return handleLoadTasks(state, action);
  TaskBloc(this._repository) : super(const TaskInitial()) {
    // При получении события LoadTasks вызывается _onLoadTasks
    on<LoadTasks>(_onLoadTasks);

    // При получении события LoadTasksByDate вызывается _onLoadTasksByDate
    on<LoadTasksByDate>(_onLoadTasksByDate);

    // Создание задачи
    on<CreateTask>(_onCreateTask);

    // Обновление задачи
    on<UpdateTask>(_onUpdateTask);

    // Удаление задачи
    on<DeleteTask>(_onDeleteTask);

    // Переключение статуса выполнения (чекбокс)
    on<ToggleTaskCompletion>(_onToggleTaskCompletion);
  }

  // -------------------------------------------------------------------------
  // _onLoadTasks - ОБРАБОТЧИК ЗАГРУЗКИ ВСЕХ ЗАДАЧ
  // -------------------------------------------------------------------------
  // async - функция асинхронная (как async thunk в Redux)
  // event - событие которое пришло (LoadTasks)
  // emit - функция для изменения состояния (аналог dispatch в Redux)
  Future<void> _onLoadTasks(
    LoadTasks event, // Событие (действие пользователя)
    Emitter<TaskState> emit, // Функция для установки нового состояния
  ) async {
    // 1. Устанавливаем состояние "загрузка" (аналог dispatch(setLoading()))
    // Это заставит BlocBuilder перерисовать виджет и показать спиннер
    emit(const TaskLoading());

    // 2. Запрашиваем данные из репозитория
    // Репозиторий сам решит откуда брать данные (локально или удалённо)
    final result = await _repository.getTasks();

    // 3. Обрабатываем результат через fold ( Either<Failure, Success> )
    // fold похож на switch-case для Either:
    // - Если Left (ошибка) - показываем ошибку
    // - Если Right (успех) - показываем данные
    result.fold(
      // Ошибка (Left) - первый аргумент fold
      // failure - объект ошибки с сообщением
      (failure) => emit(TaskError(failure.message)),

      // Успех (Right) - второй аргумент fold
      // tasks - список задач
      (tasks) => emit(
        TaskLoaded(
          tasks: tasks,
          selectedDate: DateTime.now(), // Текущая дата
        ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // _onLoadTasksByDate - ЗАГРУЗКА ЗАДАЧ ЗА КОНКРЕТНУЮ ДАТУ
  // -------------------------------------------------------------------------
  // Отличается от _onLoadTasks только тем что фильтрует задачи по дате
  // event.date - дата выбранная пользователем в календаре
  Future<void> _onLoadTasksByDate(
    LoadTasksByDate event, // Содержит дату выбранного дня
    Emitter<TaskState> emit,
  ) async {
    emit(const TaskLoading());

    final result = await _repository.getTasksByDate(event.date);

    result.fold(
      (failure) => emit(TaskError(failure.message)),
      (tasks) => emit(
        TaskLoaded(
          tasks: tasks,
          selectedDate: event.date, // Передаём выбранную дату в состояние
        ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // _onCreateTask - СОЗДАНИЕ НОВОЙ ЗАДАЧИ
  // -------------------------------------------------------------------------
  // После создания запрашиваем обновлённый список
  // Это проще чем обновлять состояние напрямую
  Future<void> _onCreateTask(
    CreateTask event, // event.task - новая задача для создания
    Emitter<TaskState> emit,
  ) async {
    // Создаём задачу в репозитории (база данных)
    await _repository.createTask(event.task);

    // Запрашиваем обновлённый список (триггерим LoadTasks)
    // Это как dispatch(loadTasks()) после createTask в Redux Thunk
    add(const LoadTasks());
  }

  // -------------------------------------------------------------------------
  // _onUpdateTask - ОБНОВЛЕНИЕ СУЩЕСТВУЮЩЕЙ ЗАДАЧИ
  // -------------------------------------------------------------------------
  Future<void> _onUpdateTask(
    UpdateTask event, // event.task - задача с обновлёнными данными
    Emitter<TaskState> emit,
  ) async {
    await _repository.updateTask(event.task);
    add(const LoadTasks()); // Обновляем список
  }

  // -------------------------------------------------------------------------
  // _onDeleteTask - УДАЛЕНИЕ ЗАДАЧИ
  // -------------------------------------------------------------------------
  Future<void> _onDeleteTask(
    DeleteTask event, // event.id - ID задачи для удаления
    Emitter<TaskState> emit,
  ) async {
    await _repository.deleteTask(event.id);
    add(const LoadTasks()); // Обновляем список
  }

  // -------------------------------------------------------------------------
  // _onToggleTaskCompletion - ПЕРЕКЛЮЧЕНИЕ СТАТУСА ВЫПОЛНЕНИЯ
  // -------------------------------------------------------------------------
  // Этот метод вызывается когда пользователь нажимает на чекбокс
  // Он меняет isCompleted на противоположное значение
  Future<void> _onToggleTaskCompletion(
    ToggleTaskCompletion event, // event.id - ID задачи
    Emitter<TaskState> emit,
  ) async {
    // repository.toggleTaskCompletion уже содержит логику:
    // 1. Найти задачу по ID
    // 2. Инвертировать isCompleted
    // 3. Сохранить обратно в БД
    await _repository.toggleTaskCompletion(event.id);
    add(const LoadTasks()); // Обновляем список
  }
}

// =============================================================================
// КАК ЭТО РАБОТАЕТ В ВИДЖЕТАХ
// =============================================================================
// 1. В BlocProvider (main.dart):
//    BlocProvider<TaskBloc>(
//      create: (context) => getIt<TaskBloc>(),
//    )
//
// 2. В StatefulWidget для загрузки при открытии страницы:
//    @override
//    void initState() {
//      super.initState();
//      context.read<TaskBloc>().add(const LoadTasks());  // Отправляем событие
//    }
//
// 3. В StatelessWidget для отображения состояния:
//    return BlocBuilder<TaskBloc, TaskState>(
//      builder: (context, state) {
//        if (state is TaskLoading) {
//          return CircularProgressIndicator();  // Спиннер
//        }
//        if (state is TaskLoaded) {
//          return ListView.builder(...);  // Список задач
//        }
//        if (state is TaskError) {
//          return Text('Ошибка: ${state.message}');
//        }
//        return SizedBox.shrink();
//      },
//    );
//
// 4. При нажатии на чекбокс:
//    CheckboxListTile(
//      value: task.isCompleted,
//      onChanged: (value) {
//        context.read<TaskBloc>().add(ToggleTaskCompletion(task.id));
//      },
//    )
