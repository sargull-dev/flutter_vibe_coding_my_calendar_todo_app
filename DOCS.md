# 📅 Calendar Todo App - Полная документация

## Оглавление

1. [Введение для frontend разработчика](#введение-для-frontend-разработчика)
2. [Архитектура Clean Architecture](#архитектура-clean-architecture)
3. [Структура проекта](#структура-проекта)
4. [State Management: BLoC паттерн](#state-management-bloc-паттерн)
5. [Dependency Injection: GetIt](#dependency-injection-getit)
6. [Навигация: GoRouter](#навигация-gorouter)
7. [База данных: SQLite](#база-данных-sqlite)
8. [Модель данных](#модель-данных)
9. [Home Widget](#home-widget)
10. [Ключевые концепции Flutter](#ключевые-концепции-flutter)

---

## Введение для frontend разработчика

### Flutter vs React: Быстрое сравнение

Если вы работаете с React, вот аналогии которые помогут понять Flutter:

| React | Flutter | Пояснение |
|-------|---------|-----------|
| `ReactDOM.render()` | `runApp()` | Точка входа в приложение |
| `Component` | `Widget` | Базовый строительный блок UI |
| `useState` | `StatefulWidget` | Компонент с состоянием |
| `useContext` | `BlocProvider` | Предоставление данных/сервисов |
| `useSelector` | `context.read<T>()` | Получение данных из хранилища |
| `Redux Provider` | `MultiBlocProvider` | Обёртка для всего приложения |
| `React Router` | `GoRouter` | Навигация между страницами |
| `Redux Thunk` | `async/await + emit` | Асинхронные операции |
| `Redux Selector` | `BlocBuilder` | Получение состояния в UI |

### Главное отличие Flutter

**React** использует JavaScript и создаёт Virtual DOM (дерево React элементов), которое затем рендерится в Real DOM.

**Flutter** использует Dart и рисует UI напрямую через собственный графический движок Skia. Flutter виджет - это НЕ HTML элемент, а полноценный объект, который отрисовывается на canvas.

```dart
// React: JSX элемент
// <div className="container">Hello</div>

// Flutter: Widget (рисуется напрямую)
Container(
  child: Text('Hello'),
)
```

---

## Архитектура Clean Architecture

### Принцип

Clean Architecture разделяет код на слои, где каждый слой знает только о слоях "ниже" себя:

```
┌─────────────────────────────────────────────┐
│           Presentation (UI)                 │  ← Виджеты, BLoC
├─────────────────────────────────────────────┤
│              Domain (Бизнес-логика)          │  ← Entities, Repositories (абстракции)
├─────────────────────────────────────────────┤
│               Data (Данные)                 │  ← Models, DataSources, RepositoryImpl
└─────────────────────────────────────────────┘
```

### Слои

1. **Presentation** - UI слой
   - `pages/` - Страницы (как page components в React Router)
   - `bloc/` - BLoC компоненты (бизнес-логика + состояние)

2. **Domain** - Бизнес-логика (не зависит от фреймворка)
   - `entities/` - Бизнес-объекты (как domain models в DDD)
   - `repositories/` - Абстрактные интерфейсы репозиториев

3. **Data** - Работа с данными
   - `models/` - Модели данных (как DTO в REST API)
   - `datasources/` - Источники данных (local/remote)
   - `repositories/` - Реализации репозиториев

### Почему так?

Это позволяет:
- Легко менять источник данных (был SQLite, стал Supabase)
- Тестировать бизнес-логику отдельно от UI
- Переиспользовать доменную логику

---

## Структура проекта

```
lib/
├── core/                          # Общий код для всего приложения
│   ├── di/                        # Dependency Injection (GetIt)
│   │   └── injection_container.dart
│   ├── error/                     # Обработка ошибок
│   │   ├── failures.dart         # Failure классы (аналог Error)
│   │   └── exceptions.dart
│   └── utils/                     # Утилиты
│       ├── database_helper.dart   # SQLite настройка
│       ├── calendar_utils.dart
│       └── home_widget_service.dart
│
├── features/                      # Фичи (домены/модули)
│   ├── calendar/                  # Модуль "Календарь"
│   │   ├── data/
│   │   │   ├── datasources/      # EventLocalDataSource, EventRemoteDataSource
│   │   │   ├── models/           # EventModel (DTO)
│   │   │   └── repositories/     # CalendarRepositoryImpl
│   │   ├── domain/
│   │   │   ├── entities/          # Event (бизнес-объект)
│   │   │   └── repositories/      # CalendarRepository (абстракция)
│   │   └── presentation/
│   │       ├── bloc/             # CalendarBloc, CalendarEvent, CalendarState
│   │       └── pages/            # CalendarPage
│   │
│   └── tasks/                    # Модуль "Задачи" (аналогичная структура)
│       ├── data/
│       ├── domain/
│       └── presentation/
│
├── shared/                        # Общий код для нескольких фич
│   ├── pages/
│   │   └── home_page.dart        # Главная страница
│   └── routes/
│       └── app_router.dart       # GoRouter настройка
│
└── main.dart                      # Точка входа
```

### Аналогия с файловой структурой React

```javascript
// React ( typical structure )
src/
├── components/       // reusable UI components
├── pages/           // page components
├── store/           // Redux store
│   ├── slices/      // reducers
│   └── index.js     // store config
├── services/        // API calls
└── App.js           // root component

// Flutter ( this project )
lib/
├── features/         // domain modules (like pages + related logic)
│   └── tasks/
│       ├── presentation/
│       │   ├── bloc/        // like Redux slices (state + reducers)
│       │   └── pages/       // like page components
│       └── data/            // like services + models
├── core/             // common utilities (like utils/)
└── main.dart         // like index.js
```

---

## State Management: BLoC паттерн

### Концепция BLoC

**BLoC (Business Logic Component)** - это паттерн для управления состоянием, разработанный Google. Он похож на Redux, но использует Streams вместо dispatch.

### Аналогия с Redux

| Redux | BLoC | Пояснение |
|-------|------|-----------|
| `store` | `Bloc` | Хранилище состояния |
| `state` | `state` | Текущее состояние |
| `action` | `event` | Событие (например, "загрузить данные") |
| `reducer` | `handler` | Функция обработки события |
| `dispatch` | `add` | Отправка события в BLoC |
| `useSelector` | `BlocBuilder` | Получение состояния в виджете |
| `useDispatch` | `context.read` | Получение BLoC для отправки событий |
| `thunk` | `async/await` | Асинхронные операции |

### Как работает BLoC

```
┌──────────────────────────────────────────────────────────────┐
│                         BLoC                                 │
│  ┌──────────┐    ┌─────────────┐    ┌──────────────────┐    │
│  │  Events  │ -> │  handlers   │ -> │      States      │    │
│  │ (вход)   │    │ (логика)    │    │     (выход)      │    │
│  └──────────┘    └─────────────┘    └──────────────────┘    │
│       ^                                     │                │
│       │                                     v                │
│  context.read     <-  BlocBuilder  ->   UI Widgets           │
│  <TaskBloc>.add()                          (перерисовка)     │
└──────────────────────────────────────────────────────────────┘
```

### Структура BLoC файлов

В Redux есть `slice.js` который объединяет reducer, actions, selectors.
В BLoC это три отдельных файла:

1. **task_event.dart** - События (аналог Actions)
2. **task_state.dart** - Состояния (аналог State)
3. **task_bloc.dart** - Логика (аналог Reducer + Thunk)

### Пример: TaskBloc

#### task_event.dart (События)

```dart
// Это как Action Types + Action Creators в Redux

// Базовый класс для всех событий
abstract class TaskEvent extends Equatable {
  const TaskEvent();
  
  // props - для сравнения событий (как useSelector сравнивает state)
  @override
  List<Object?> get props => [];
}

// Событие: загрузить все задачи
class LoadTasks extends TaskEvent {
  const LoadTasks();
}

// Событие: загрузить задачи за конкретную дату
class LoadTasksByDate extends TaskEvent {
  final DateTime date;  // payload (как в Redux action)
  const LoadTasksByDate(this.date);
  
  @override
  List<Object?> get props => [date];  // для оптимизации перерисовки
}

// Событие: создать задачу
class CreateTask extends TaskEvent {
  final Task task;
  const CreateTask(this.task);
  
  @override
  List<Object?> get props => [task];
}

// Событие: удалить задачу
class DeleteTask extends TaskEvent {
  final String id;
  const DeleteTask(this.id);
}
```

#### task_state.dart (Состояния)

```dart
// Это как Reducer State в Redux
// Каждый класс - это возможное СОСТОЯНИЕ экрана

// Базовый класс (аналог InitialState в Redux)
abstract class TaskState extends Equatable {
  const TaskState();
  @override
  List<Object?> get props => [];
}

// Начальное состояние
class TaskInitial extends TaskState {}

// Состояние загрузки (аналог isLoading: true)
class TaskLoading extends TaskState {}

// Состояние успеха (данные загружены)
class TaskLoaded extends TaskState {
  final List<Task> tasks;         // данные
  final DateTime selectedDate;    // выбранная дата
  
  const TaskLoaded({
    required this.tasks, 
    required this.selectedDate
  });
  
  @override
  List<Object?> get props => [tasks, selectedDate];  // сравнение
}

// Состояние ошибки
class TaskError extends TaskState {
  final String message;  // сообщение об ошибке
  
  const TaskError(this.message);
  
  @override
  List<Object?> get props => [message];
}
```

#### task_bloc.dart (Логика)

```dart
// Это как Reducer + Thunk в Redux

class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final TaskRepository _repository;  // зависимость (DI)
  
  // Конструктор - регистрируем обработчики событий
  TaskBloc(this._repository) : super(const TaskInitial()) {
    // on<Event> - обработчик события (как case в reducer)
    on<LoadTasks>(_onLoadTasks);
    on<LoadTasksByDate>(_onLoadTasksByDate);
    on<CreateTask>(_onCreateTask);
    on<DeleteTask>(_onDeleteTask);
  }
  
  // Обработчик события LoadTasks (аналог thunk)
  Future<void> _onLoadTasks(
    LoadTasks event,           // событие (action)
    Emitter<TaskState> emit     // функция для изменения состояния
  ) async {
    // 1. Показываем состояние загрузки (как dispatch(setLoading()))
    emit(const TaskLoading());
    
    // 2. Вызываем repository (аналог API call в thunk)
    final result = await _repository.getTasks();
    
    // 3. Обрабатываем результат (Either - Either<Failure, Success>)
    result.fold(
      // Если ошибка (Left) - показываем ошибку
      (failure) => emit(TaskError(failure.message)),
      // Если успех (Right) - показываем данные
      (tasks) => emit(TaskLoaded(
        tasks: tasks, 
        selectedDate: DateTime.now()
      )),
    );
  }
  
  // Аналогично для других событий...
}
```

### Использование BLoC в виджетах

```dart
// Ввиджете (аналог React компонента)
class TaskListWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // BlocBuilder - аналог useSelector в Redux
    // Автоматически перерисовывает виджет при изменении состояния
    return BlocBuilder<TaskBloc, TaskState>(
      // builder вызывается при каждом изменении state
      builder: (context, state) {
        // Обработка разных состояний (как switch в reducer)
        if (state is TaskLoading) {
          return CircularProgressIndicator();  // спиннер загрузки
        }
        
        if (state is TaskLoaded) {
          return ListView.builder(
            itemCount: state.tasks.length,
            itemBuilder: (context, index) {
              return ListTile(
                title: Text(state.tasks[index].title),
                // При клике отправляем событие (аналог dispatch)
                onTap: () => context.read<TaskBloc>().add(
                  DeleteTask(state.tasks[index].id)
                ),
              );
            },
          );
        }
        
        if (state is TaskError) {
          return Text('Error: ${state.message}');
        }
        
        return const SizedBox.shrink();
      },
    );
  }
}
```

### Отправка событий из виджета

```dart
// Аналог dispatch(deleteTask(id)) в Redux

// Из обработчика
context.read<TaskBloc>().add(DeleteTask(taskId));

// Или из StatefulWidget в initState
@override
void initState() {
  super.initState();
  // При загрузке страницы запрашиваем задачи
  context.read<TaskBloc>().add(const LoadTasks());
}
```

---

## Dependency Injection: GetIt

### Концепция

**GetIt** - это Service Locator (локатор сервисов). Он создаёт объекты и предоставляет к ним доступ по запросу.

### Аналогия с React

```javascript
// React: обычно через Context
const UserContext = createContext();
function App() {
  return (
    <UserContext.Provider value={userService}>
      <Children />
    </UserContext.Provider>
  );
}

// Flutter: GetIt - глобальный "контейнер"
final getIt = GetIt.instance;
getIt.registerLazySingleton<UserService>(() => UserServiceImpl());
// Где угодно в коде:
final userService = getIt<UserService>();
```

### Регистрация зависимостей

```dart
// injection_container.dart

final getIt = GetIt.instance;  // глобальный экземпляр

Future<void> initDependencies() async {
  // 1. Инициализируем Supabase (как firebase.initializeApp())
  await Supabase.initialize(url: '', anonKey: '');
  
  // 2. Регистрируем Supabase клиент (синглтон - один на всё приложение)
  getIt.registerLazySingleton<SupabaseClient>(
    () => Supabase.instance.client
  );
  
  // 3. Регистрируем DatabaseHelper (синглтон)
  getIt.registerLazySingleton<DatabaseHelper>(
    () => DatabaseHelper()
  );
  
  // 4. Регистрируем DataSource (синглтон)
  getIt.registerLazySingleton<TaskLocalDatasource>(
    () => TaskLocalDatasourceImpl(getIt<DatabaseHelper>())
  );
  
  // 5. Регистрируем Repository (синглтон)
  getIt.registerLazySingleton<TaskRepository>(
    () => TaskRepositoryImpl(getIt<TaskLocalDatasource>())
  );
  
  // 6. Регистрируем BLoC (Factory - новый экземпляр каждый раз)
  // Factory потому что BLoC содержит состояние
  getIt.registerFactory<TaskBloc>(
    () => TaskBloc(getIt<TaskRepository>())
  );
}
```

### Типы регистрации

| Метод | Аналог | Описание |
|-------|--------|----------|
| `registerSingleton` | `useSingleton` | Один объект навсегда (создаётся сразу) |
| `registerLazySingleton` | `useLazySingleton` | Один объект, создаётся при первом запросе |
| `registerFactory` | `useFactory` | Новый объект при каждом запросе |

### Использование GetIt

```dart
// Получить экземпляр
final taskBloc = getIt<TaskBloc>();

// В BLoC провайдере
BlocProvider<TaskBloc>(
  create: (context) => getIt<TaskBloc>(),  // создаём через DI
)
```

---

## Навигация: GoRouter

### Концепция

**GoRouter** - это библиотека для декларативной навигации во Flutter. Она заменяет стандартный `Navigator`.

### Аналогия с React Router

```javascript
// React Router v6
function App() {
  return (
    <Routes>
      <Route path="/" element={<Home />} />
      <Route path="/calendar" element={<Calendar />} />
    </Routes>
  );
}

// Flutter с GoRouter
final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => Home()),
    GoRoute(path: '/calendar', builder: (context, state) => Calendar()),
  ],
);

// В MaterialApp
MaterialApp.router(
  routerConfig: appRouter,
)
```

### Навигация между экранами

```dart
// Программная навигация (аналог useNavigate())
context.go('/calendar');   // переход без истории
context.push('/tasks');     // переход с историей (можно back)

// Получить параметры маршрута
GoRoute(
  path: '/tasks/:id',
  builder: (context, state) {
    final taskId = state.pathParameters['id'];  // /tasks/123 -> '123'
    return TaskDetailPage(taskId: taskId!);
  },
);
```

---

## База данных: SQLite

### Концепция

Приложение использует **SQLite** для локального хранения данных. Это как IndexedDB или localStorage в браузере, но с SQL запросами.

### Структура таблиц

```sql
-- Таблица событий календаря
CREATE TABLE events (
  id TEXT PRIMARY KEY,           -- уникальный ID
  title TEXT NOT NULL,            -- название
  date INTEGER NOT NULL,          -- дата (timestamp)
  description TEXT,               -- описание
  calendar_id TEXT,               -- ID календаря
  google_event_id TEXT,           -- ID в Google Calendar
  apple_event_id TEXT,            -- ID в Apple Calendar
  is_synced INTEGER DEFAULT 0,    -- синхронизировано ли
  created_at INTEGER NOT NULL,     -- время создания
  updated_at INTEGER NOT NULL      -- время обновления
);

-- Таблица задач
CREATE TABLE tasks (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  is_completed INTEGER DEFAULT 0,  -- 0 = false, 1 = true
  due_date INTEGER,                 -- срок выполнения
  is_synced INTEGER DEFAULT 0,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
);

-- Таблица очереди синхронизации (для offline-first)
CREATE TABLE sync_queue (
  id TEXT PRIMARY KEY,
  entity_id TEXT NOT NULL,          -- ID сущности
  entity_type TEXT NOT NULL,       -- 'event' или 'task'
  operation TEXT NOT NULL,         -- 'create', 'update', 'delete'
  created_at INTEGER NOT NULL,
  retry_count INTEGER DEFAULT 0
);
```

### DatabaseHelper

```dart
class DatabaseHelper {
  static const _databaseName = 'calendar_todo.db';
  static const _databaseVersion = 1;
  
  static Database? _database;  // кэш соединения
  
  // Геттер с ленивой инициализацией
  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }
  
  // Создание базы и таблиц
  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _databaseName);  // путь к файлу БД
    
    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,  // колбэк при создании
    );
  }
  
  // Создание таблиц
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE tasks (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        ...
      )
    ''');
  }
}
```

### Операции с базой

```dart
// Query (SELECT)
final maps = await db.query(
  'tasks',
  where: 'is_completed = ?',    // WHERE условие
  whereArgs: [0],              // параметры для WHERE
  orderBy: 'created_at DESC', // сортировка
);

// Insert
await db.insert('tasks', {'id': '1', 'title': 'Task 1'});

// Update
await db.update(
  'tasks',
  {'title': 'New title'},
  where: 'id = ?',
  whereArgs: ['1'],
);

// Delete
await db.delete('tasks', where: 'id = ?', whereArgs: ['1']);
```

---

## Модель данных

### Entity vs Model

| Entity (Domain) | Model (Data) |
|-----------------|--------------|
| Бизнес-объект | DTO для хранения/передачи |
| Не знает про БД | Знает про формат хранения |
| `Task` | `TaskModel` |
| Immutable | Mutable |

### Entity: Task

```dart
// lib/features/tasks/domain/entities/task.dart

// Entity - это "чистый" бизнес-объект
// Он НЕ знает как хранится в БД или как передаётся по сети
class Task extends Equatable {
  final String id;
  final String title;
  final bool isCompleted;
  final DateTime? dueDate;
  final bool isSynced;
  final DateTime createdAt;
  final DateTime updatedAt;
  
  // copyWith - иммутабельное обновление
  // (аналог {...task, title: 'new'} в JS)
  Task copyWith({
    String? id,
    String? title,
    bool? isCompleted,
    DateTime? dueDate,
    bool? isSynced,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      // ...
    );
  }
  
  // Equatable - для сравнения объектов
  // Без него == сравнивает по ссылке, не по содержимому
  @override
  List<Object?> get props => [id, title, isCompleted, ...];
}
```

### Model: TaskModel

```dart
// lib/features/tasks/data/models/task_model.dart

// Model - это объект для работы с данными
// Знает как преобразовать в/из JSON и БД
class TaskModel extends Equatable {
  final String id;
  final String title;
  final bool isCompleted;
  final DateTime? dueDate;
  // ...
  
  // Из JSON (как при парсинге API ответа)
  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['id'] as String,
      title: json['title'] as String,
      isCompleted: json['is_completed'] as bool? ?? false,
      // SQLite хранит даты как строки ISO8601
      dueDate: json['due_date'] != null
          ? DateTime.parse(json['due_date'] as String)
          : null,
      // ...
    );
  }
  
  // В JSON (для отправки на сервер)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'is_completed': isCompleted,  // bool -> JSON bool
      'due_date': dueDate?.toIso8601String(),  // DateTime -> строка
      // ...
    };
  }
  
  // Конвертация Entity -> Model (при сохранении в БД)
  factory TaskModel.fromEntity(Task task) {
    return TaskModel(
      id: task.id,
      title: task.title,
      // ...
    );
  }
}
```

---

## Home Widget

### Концепция

**Home Widget** - это мини-приложение на домашнем экране телефона (как виджет погоды или часов на iOS/Android).

### Как это работает

```
┌─────────────────────────────────────────────────────────────┐
│                      Android/iOS                            │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  ┌─────────────┐         ┌─────────────────────────────┐  │
│  │ Home Screen │         │      Main App                │  │
│  │             │         │                             │  │
│  │ ┌─────────┐ │  Data   │  ┌───────────────────────┐  │  │
│  │ │ Widget  │ │ <------ │  │  HomeWidgetService    │  │  │
│  │ │         │ │         │  │  (updateWidget)       │  │  │
│  │ └─────────┘ │         │  └───────────────────────┘  │  │
│  │             │         │                             │  │
│  └─────────────┘         └─────────────────────────────┘  │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

### Android Widget

```kotlin
// android/app/src/main/kotlin/.../CalendarTodoWidgetProvider.kt

class CalendarTodoWidgetProvider : AppWidgetProvider() {
    // Этот метод вызывается системой при обновлении виджета
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        // Обновляем каждый экземпляр виджета
        for (appWidgetId in appWidgetIds) {
            updateAppWidget(context, appWidgetManager, appWidgetId)
        }
    }
    
    // Функция обновления одного виджета
    internal companion object {
        fun updateAppWidget(...) {
            // Загружаем данные из SharedPreferences
            // Формируем RemoteViews (UI виджета)
            // Обновляем виджет
        }
    }
}
```

### Flutter Side (HomeWidgetService)

```dart
// lib/core/utils/home_widget_service.dart

class HomeWidgetService {
  // Инициализация (вызывается в main.dart)
  static Future<void> initialize() async {
    // На Android: инициализируем платформенный канал
    // На iOS: настраиваем widgetCenter
  }
  
  // Обновление виджета с данными из приложения
  static Future<void> updateWidget({
    required List<Map<String, dynamic>> events,
    required List<Map<String, dynamic>> tasks,
    required String selectedDate,
  }) async {
    // Сохраняем данные в SharedPreferences (Android)
    // Или UserDefaults (iOS)
    // Система читает эти данные и обновляет виджет
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('widget_events', jsonEncode(events));
    await prefs.setString('widget_tasks', jsonEncode(tasks));
    await prefs.setString('widget_date', selectedDate);
    
    // Уведомляем систему что данные обновлены
    if (Platform.isAndroid) {
      // Вызываем метод Android виджета через MethodChannel
      const channel = MethodChannel('home_widget_flutter');
      await channel.invokeMethod('updateWidget');
    }
  }
}
```

---

## Ключевые концепции Flutter

### Widgets

**Widget** - это основной строительный блок UI. Всё во Flutter - виджет.

```dart
// StatelessWidget - виджет без состояния (аналог React.memo)
class MyWidget extends StatelessWidget {
  final String title;  // пропсы (как props в React)
  
  const MyWidget({super.key, required this.title});
  
  @override
  Widget build(BuildContext context) {
    // build() аналогичен render()
    return Text(title);
  }
}

// StatefulWidget - виджет с состоянием (аналог useState)
class CounterWidget extends StatefulWidget {
  @override
  State<CounterWidget> createState() => _CounterWidgetState();
}

class _CounterWidgetState extends State<CounterWidget> {
  int _count = 0;  // состояние (аналог useState)
  
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text('Count: $_count'),
        // setState аналогичен useState setter
        ElevatedButton(
          onPressed: () => setState(() => _count++),
          child: Text('Increment'),
        ),
      ],
    );
  }
}
```

### BuildContext

**BuildContext** - это "ссылка" на местоположение виджета в дереве. Он нужен для:
- Доступа к теме (`Theme.of(context)`)
- Доступа к размерам (`MediaQuery.of(context)`)
- Доступа к BLoC (`context.read<T>()`)
- Навигации (`context.go('/route')`)

```dart
// BuildContext как "информация о местоположении"
Widget build(BuildContext context) {
  // Контекст позволяет получить данные "сверху" из дерева
  final theme = Theme.of(context);      // тема приложения
  final size = MediaQuery.of(context);   // размер экрана
  final bloc = context.read<TaskBloc>(); // BLoC провайдер
  
  return Container();
}
```

### Key

**Key** - это идентификатор виджета для оптимизации перерисовки.

```dart
// Key используется для:
// 1. Сохранения состояния при перерисовке
// 2. Оптимизации (Flutter понимает какой виджет изменился)

// Обычно Flutter сам управляет ключами
// Но для списков важно указывать UniqueKey или ValueKey
ListView.builder(
  itemBuilder: (context, index) {
    return ListTile(
      key: ValueKey(task.id),  // уникальный ключ для каждого элемента
      title: Text(task.title),
    );
  },
);
```

### Navigator и GoRouter

```dart
// Navigator 1.0 (старый способ)
Navigator.push(
  context,
  MaterialPageRoute(builder: (context) => NewPage()),
);

// Navigator 2.0 с GoRouter (рекомендуется)
context.go('/new-page');  // программная навигация

// Или через push (добавляет в историю)
context.push('/new-page');
```

### Material Design

Flutter использует **Material Design** - систему дизайна от Google.

```dart
// MaterialApp - базовый виджет приложения
MaterialApp(
  theme: ThemeData(
    // Цветовая схема
    colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
    // Использовать Material 3
    useMaterial3: true,
  ),
  home: Scaffold(
    // Scaffold - базовая структура страницы (AppBar, Body, BottomNav)
    appBar: AppBar(title: Text('Title')),
    body: Center(child: Text('Content')),
    floatingActionButton: FloatingActionButton(
      onPressed: () {},
      child: Icon(Icons.add),
    ),
  ),
);
```

### Популярные Widgets

| Widget | Аналог HTML | Описание |
|--------|-------------|----------|
| `Text` | `<span>`, `<p>` | Текст |
| `Container` | `<div>` | Блок с параметрами |
| `Row` | `flex` (display: flex) | Горизонтальный ряд |
| `Column` | `flex-direction: column` | Вертикальный столбец |
| `ListView` | `<ul>`, `<ScrollView>` | Прокручиваемый список |
| `Image` | `<img>` | Изображение |
| `Icon` | SVG, emoji | Иконка |
| `ElevatedButton` | `<button class="primary">` | Кнопка |
| `TextField` | `<input>`, `<textarea>` | Поле ввода |
| `Checkbox` | `<input type="checkbox">` | Чекбокс |
| `Switch` | toggle | Переключатель |
| `Card` | card component | Карточка с тенью |
| `Divider` | `<hr>` | Разделитель |

### Расположение виджетов

```dart
// Основные layout виджеты

// Row - горизонтальная линия (flex-direction: row)
Row(
  children: [
    Icon(Icons.star),
    Text('Hello'),
    ElevatedButton(onPressed: () {}, child: Text('Click')),
  ],
)

// Column - вертикальная колонка (flex-direction: column)
Column(
  children: [
    Text('Title'),
    Image.network('url'),
    Text('Description'),
  ],
)

// Stack - наложение элементов (position: absolute)
Stack(
  children: [
    Container(color: Colors.blue),
    Positioned(
      top: 10,
      left: 10,
      child: Text('Overlay'),
    ),
  ],
)

// Center - центрирование (justify-content: center, align-items: center)
Center(
  child: Text('Centered'),
)

// Expanded - занять всё оставшееся пространство (flex: 1)
Row(
  children: [
    Text('Fixed'),
    Expanded(child: Text('Takes remaining space')),
  ],
)
```

### SizedBox vs Container

```dart
// SizedBox - простой виджет для задания размера ( легковесный )
SizedBox(
  width: 100,
  height: 50,
  child: Text('Box'),
)

// Container - более тяжёлый, но с большими возможностями
// (background, border, padding, margin, transform)
Container(
  width: 100,
  height: 50,
  padding: EdgeInsets.all(8),
  margin: EdgeInsets.symmetric(vertical: 10),
  decoration: BoxDecoration(
    color: Colors.blue,
    borderRadius: BorderRadius.circular(8),
  ),
  child: Text('Box'),
)
```

---

## Паттерны и антипаттерны

### Паттерн: Repository

```dart
// Абстракция (domain layer)
abstract class TaskRepository {
  Future<Either<Failure, List<Task>>> getTasks();
  Future<Either<Failure, Task>> createTask(Task task);
}

// Реализация (data layer)
class TaskRepositoryImpl implements TaskRepository {
  final TaskLocalDatasource _datasource;
  
  @override
  Future<Either<Failure, List<Task>>> getTasks() async {
    try {
      final tasks = await _datasource.getTasks();
      return Right(tasks);  // Either<Failure, Success>
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));  // вернуть ошибку
    }
  }
}
```

### Паттерн: Either (Dartz)

```dart
// Either<Failure, Success> - замена try/catch для функций
// Left = Failure (ошибка), Right = Success (успех)

// Использование
final result = await repository.getTasks();

result.fold(
  (failure) => print('Error: ${failure.message}'),   // Left
  (tasks) => print('Tasks: ${tasks.length}'),       // Right
);

// Это как:
// try {
//   final tasks = await repository.getTasks();
//   print(tasks);
// } catch (e) {
//   print('Error: $e');
// }
```

### Паттерн: BLoC для состояния экрана

```dart
// Плохо: состояние в StatefulWidget
class BadWidget extends StatefulWidget {
  @override
  State<BadWidget> createState() => _BadWidgetState();
}

class _BadWidgetState extends State<BadWidget> {
  List<Task> _tasks = [];  // состояние "размазано" по виджету
  bool _isLoading = false;
  String? _error;
  
  Future<void> _loadTasks() async {
    setState(() { _isLoading = true; });
    try {
      final tasks = await api.getTasks();
      setState(() { _tasks = tasks; _isLoading = false; });
    } catch (e) {
      setState(() { _error = e.toString(); _isLoading = false; });
    }
  }
}

// Хорошо: состояние в BLoC
class GoodWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TaskBloc, TaskState>(
      builder: (context, state) {
        if (state is TaskLoading) return CircularProgressIndicator();
        if (state is TaskError) return Text(state.message);
        if (state is TaskLoaded) return ListView(...);
        return SizedBox.shrink();
      },
    );
  }
}
```

---

## Тестирование

### BLoC Test

```dart
// test/task_bloc_test.dart

void main() {
  late TaskBloc taskBloc;
  late MockTaskRepository mockRepository;
  
  setUp(() {
    // Создаём мок репозитория
    mockRepository = MockTaskRepository();
    // Создаём BLoC с моком
    taskBloc = TaskBloc(mockRepository);
  });
  
  test('LoadTasks emits [TaskLoading, TaskLoaded] when success', () async {
    // Подготовка: мок возвращает список задач
    when(mockRepository.getTasks())
        .thenAnswer((_) async => Right([Task(...)]));
    
    // Ожидание: результат
    final expected = [
      const TaskLoading(),
      isA<TaskLoaded>(),  // любой TaskLoaded
    ];
    
    // Проверка
    expectLater(taskBloc.stream, emitsInOrder(expected));
    
    // Действие: отправляем событие
    taskBloc.add(const LoadTasks());
  });
}
```

---

## Полезные команды Flutter
