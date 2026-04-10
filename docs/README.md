# 📱 Calendar Todo App - Документация для Frontend разработчика

## 🎯 Оглавление

1. [Как работает Flutter (для React разработчиков)](#как-работает-flutter-для-react-разработчиков)
2. [Структура проекта](#структура-проекта)
3. [Архитектура Clean Architecture](#архитектура-clean-architecture)
4. [State Management - BLoC](#state-management---bloc)
5. [Навигация - GoRouter](#навигация---gorouter)
6. [Локальная база данных](#локальная-база-данных)
7. [Dependency Injection](#dependency-injection)
8. [Home Widget](#home-widget)
9. [Описание ключевых файлов](#описание-ключевых-файлов)

---

## 🧠 Как работает Flutter (для React разработчиков)

### Аналогии React → Flutter

| React | Flutter | Пояснение |
|-------|---------|-----------|
| `ReactDOM.render()` | `runApp()` | Точка входа в приложение |
| `Component` | `Widget` | Базовый строительный блок UI |
| `useState()` | `StatefulWidget` / `setState()` | Управление состоянием |
| `useEffect()` | `initState()` / `didChangeDependencies()` | Жизненный цикл |
| `Context` / `Redux` | `BLoC` / `Cubit` | Управление глобальным состоянием |
| `React Router` | `GoRouter` | Навигация между страницами |
| `props` | Конструктор виджета | Передача данных в компонент |
| `state` | `State` класс | Внутреннее состояние компонента |

### Главное отличие Flutter от React

**React** использует Virtual DOM и рендерит HTML элементы:
```
JSX → Virtual DOM → Real DOM (HTML)
```

**Flutter** рисует пиксели напрямую (Skia/NanoSurface):
```
Dart Code → Widget Tree → Skia Canvas → Real Pixels
```

Это значит Flutter НЕ использует HTML/CSS. Всё - виджеты написанные на Dart.

---

## 🏗 Структура проекта

```
lib/
├── main.dart                    # 👈 Точка входа - как index.js
├── core/                       # Общие утилиты и конфигурация
│   ├── di/                    # Dependency Injection (как useEffect/useContext)
│   │   └── injection_container.dart
│   ├── error/                 # Обработка ошибок
│   │   ├── failures.dart      # Ошибки в Either<Failure, Success>
│   │   └── exceptions.dart    # Исключения
│   └── utils/                 # Вспомогательные функции
│       ├── database_helper.dart  # SQLite база данных
│       ├── calendar_utils.dart   # Утилиты для дат
│       └── home_widget_service.dart # Home Widget
│
├── features/                  # 🎯 Фичи (как modules/ в Redux)
│   ├── calendar/              # Календарь
│   │   ├── data/            # Реализация (как API layer)
│   │   │   ├── datasources/ # Источники данных (local/remote)
│   │   │   ├── models/      # Модели данных (DTO)
│   │   │   └── repositories/# Реализация репозитория
│   │   ├── domain/          # Бизнес-логика (чистый код)
│   │   │   ├── entities/    # Сущности (как types)
│   │   │   ├── repositories/ # Абстракции (контракты)
│   │   │   └── usecases/    # Сценарии использования
│   │   └── presentation/     # UI слой
│   │       ├── bloc/        # BLoC (как useReducer + Context)
│   │       ├── pages/       # Страницы (как Pages в React Router)
│   │       └── widgets/     # Виджеты (как Components)
│   │
│   └── tasks/               # Задачи (аналогично calendar)
│
└── shared/                   # Общие ресурсы
    ├── pages/               # Общие страницы
    │   └── home_page.dart  # Главная страница
    ├── routes/             # Маршрутизация
    │   └── app_router.dart # Конфигурация GoRouter
    └── theme/              # Темы оформления
```

**Аналогия для понимания:**
```
React App          →  Flutter App
src/pages/         →  lib/features/*/presentation/pages/
src/components/    →  lib/features/*/presentation/widgets/
src/store/         →  lib/features/*/presentation/bloc/
src/api/          →  lib/features/*/data/
src/types/        →  lib/features/*/domain/entities/
```

---

## 🏛 Архитектура Clean Architecture

Это как **слоеная архитектура** - каждый слой знает только о слое уровня ниже:

```
┌─────────────────────────────────────────────┐
│           PRESENTATION (UI)                  │  ← Видит только BLOC
│   Pages, Widgets, BLoC                      │
├─────────────────────────────────────────────┤
│           DOMAIN (Бизнес-логика)            │  ← Чистый Dart, ничего не знает о Flutter
│   Entities, UseCases, Repository Interfaces │
├─────────────────────────────────────────────┤
│           DATA (Реализация)                 │  ← Реализует контракты Domain
│   Repository Impl, DataSources, Models      │
└─────────────────────────────────────────────┘
```

### Поток данных:

```
User Action → Widget → BLoC → UseCase → Repository → DataSource → Database

Response ← Widget ← BLoC ← UseCase ← Repository ← DataSource ← Database
```

### Почему так:

1. **Domain** - можно тестировать без Flutter (чистый Dart)
2. **Data** - можно менять источник данных (SQLite → API) не трогая UI
3. **Presentation** - можно менять UI не трогая логику

---

## 📊 State Management - BLoC

**BLoC** = **B**usiness **Lo**gic **C**omponent

Это как **useReducer + Context** в React, но более формализованный:

### Аналогия React → BLoC

```javascript
// React useReducer
const [state, dispatch] = useReducer(reducer, initialState);

// Flutter BLoC
// state - состояние (как state)
// emit - обновление состояния (как dispatch)
// events - действия (как action types)
```

### Структура BLoC:

```
CalendarBloc
├── Events (события)    → Что-то произошло (нажали кнопку, загрузили данные)
│   ├── LoadEvents
│   ├── CreateEvent
│   └── DeleteEvent
│
├── State (состояние)  → Текущее состояние UI
│   ├── CalendarInitial
│   ├── CalendarLoading
│   ├── CalendarLoaded
│   └── CalendarError
│
└── Bloc (обработка)   → Принимает event, делает работу, emit новый state
```

### Пример потока:

```
1. Пользователь нажал кнопку "Добавить"
   ↓
2. Widget вызывает context.read<CalendarBloc>().add(CreateEvent(event))
   ↓ (event попадает в Bloc)
3. Bloc проверяет: "О, CreateEvent! Нужно создать событие"
   ↓
4. Bloc вызывает repository.createEvent(event)
   ↓
5. Repository вызывает localDataSource.insertEvent(event)
   ↓
6. Данные сохраняются в SQLite
   ↓
7. Repository возвращает результат
   ↓
8. Bloc получает результат и делает emit(CalendarLoaded(...))
   ↓
9. Widget перерисовывается (build вызывается заново)
```

---

## 🧭 Навигация - GoRouter

**GoRouter** во Flutter - это как **React Router** в React:

```javascript
// React Router v6
<Routes>
  <Route path="/" element={<Home />} />
  <Route path="/calendar" element={<Calendar />} />
  <Route path="/tasks" element={<Tasks />} />
</Routes>
```

```dart
// GoRouter во Flutter
final appRouter = GoRouter(
  initialLocation: '/',       // как basename
  routes: [
    GoRoute(
      path: '/',              // маршрут
      builder: (context, state) => const HomePage(), // компонент
    ),
    GoRoute(
      path: '/calendar',
      builder: (context, state) => const CalendarPage(),
    ),
    GoRoute(
      path: '/tasks',
      builder: (context, state) => const TaskPage(),
    ),
  ],
);
```

Использование в MaterialApp:
```dart
MaterialApp.router(
  routerConfig: appRouter,  // передаем роутер
)
```

---

## 💾 Локальная база данных

### Зачем нужна?

Flutter работает **offline-first**:
1. Все данные сохраняются локально в SQLite
2. При изменении данных - запись в локальную БД
3. Фоновая синхронизация с сервером (Supabase)

### Структура SQLite:

```
events               tasks              sync_queue
─────────────       ───────────        ───────────
id (PK)             id (PK)            id (PK)
title               title              entity_id
date                is_completed       entity_type
description         due_date           operation
calendar_id         is_synced          created_at
google_event_id     created_at         retry_count
apple_event_id      updated_at
is_synced
created_at
updated_at
```

**PK** = Primary Key (как `id` в MongoDB)
**is_synced** = флаг синхронизации (0 = не синхронизировано, 1 = синхронизировано)

---

## 💉 Dependency Injection

**GetIt** во Flutter - это как **useContext + useEffect** для предоставления сервисов:

```javascript
// React Context (упрощенно)
const AppContext = createContext();

function App() {
  const [repository] = useState(new Repository());
  return (
    <AppContext.Provider value={repository}>
      <Child />
    </AppContext.Provider>
  );
}

function Child() {
  const repository = useContext(AppContext); // получаем из контекста
}
```

```dart
// GetIt (Flutter)
final getIt = GetIt.instance;

// Регистрация (как создание в useState)
getIt.registerLazySingleton<DatabaseHelper>(() => DatabaseHelper());

// Получение (как useContext)
final db = getIt<DatabaseHelper>();
```

### Зачем это нужно?

1. **Не нужно передавать зависимости через конструкторы** - просто запросил и получил
2. **Singleton** - один экземпляр на всё приложение (как глобальный state)
3. **Factory** - новый экземпляр каждый раз (как useState)

---

## 🖥 Home Widget

### Что это?

**Home Widget** - это маленькое приложение на домашнем экране телефона (как виджет погоды в iOS/Android).

### Как работает:

```
┌──────────────────────────────────────────────────────┐
│                    Flutter App                        │
│                                                       │
│  ┌──────────────────┐    ┌────────────────────────┐  │
│  │ HomePage         │    │ HomeWidget (Android/iOS) │  │
│  │ (основной UI)    │───▶│ (мини-версия на        │  │
│  │                  │    │  домашнем экране)       │  │
│  └──────────────────┘    └────────────────────────┘  │
│           │                           │               │
│           ▼                           ▼               │
│  ┌──────────────────┐    ┌────────────────────────┐  │
│  │ HomeWidgetService │◀───│ Platform Channels       │  │
│  │ (обновление виджета)│    │ (мост между Flutter   │  │
│  │                   │    │  и нативным кодом)     │  │
│  └──────────────────┘    └────────────────────────┘  │
└──────────────────────────────────────────────────────┘
```

### Layout виджета:

```
┌─────────────────┬─────────────────┐
│                 │                 │
│   📅 Calendar   │   ✅ Tasks     │
│                 │                 │
│  События:       │  □ Купить хлеб │
│  • Митинг 14:00 │  ☑ Позвонить  │
│  • Обед 12:00   │  □ Встреча     │
│                 │                 │
└─────────────────┴─────────────────┘
```

---

## 📁 Описание ключевых файлов

### main.dart - Точка входа

```dart
import 'package:flutter/material.dart';      // Flutter UI фреймворк
import 'package:flutter_bloc/flutter_bloc.dart'; // BLoC провайдер
import 'core/di/injection_container.dart';   // GetIt - DI контейнер
import 'core/utils/home_widget_service.dart'; // Сервис для Home Widget
import 'features/calendar/presentation/bloc/calendar_bloc.dart';  // BLoC календаря
import 'features/tasks/presentation/bloc/task_bloc.dart';      // BLoC задач
import 'shared/routes/app_router.dart';      // GoRouter конфиг

// ┌─────────────────────────────────────────────────────────────┐
// │ main() - Аналог index.js в React                           │
// │ Это ПЕРВАЯ функция которая выполняется при запуске          │
// └─────────────────────────────────────────────────────────────┘
void main() async {
  // WidgetsFlutterBinding.ensureInitialized() - обязательная строка
  // Перед вызовом любых асинхронных операций Flutter
  WidgetsFlutterBinding.ensureInitialized();

  // Инициализируем Dependency Injection (создаем все сервисы)
  await initDependencies();

  // Инициализируем Home Widget (для домашнего экрана)
  await HomeWidgetService.initialize();

  // Запускаем приложение - аналог ReactDOM.render()
  runApp(const MyApp());
}

// ┌─────────────────────────────────────────────────────────────┐
// │ MyApp - Главный виджет приложения (аналог <App />)        │
// │ StatelessWidget = компонент без состояния (как React.memo) │
// └─────────────────────────────────────────────────────────────┘
class MyApp extends StatelessWidget {
  const MyApp({super.key}); // key в Flutter = key в React

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      // MultiBlocProvider = оборачиваем всё приложение в BLoC контексты
      // Это как <Provider store={store}> в Redux
      providers: [
        // Создаем CalendarBloc через GetIt (DI)
        BlocProvider<CalendarBloc>(
          create: (context) => getIt<CalendarBloc>(),
        ),
        // Создаем TaskBloc через GetIt (DI)
        BlocProvider<TaskBloc>(
          create: (context) => getIt<TaskBloc>(),
        ),
      ],
      child: MaterialApp.router(
        // MaterialApp = базовая тема Material Design (как Bootstrap)
        // .router = используем GoRouter для навигации
        title: 'Calendar Todo App',
        debugShowCheckedModeBanner: false, // убрать баннер DEBUG
        theme: ThemeData(
          // Тема приложения (как CSS variables)
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          useMaterial3: true, // Material Design 3
        ),
        routerConfig: appRouter, // Передаем настройки роутера
      ),
    );
  }
}
```

---

### home_page.dart - Главная страница

```dart
// StatefulWidget = виджет СО СОСТОЯНИЕМ
// (аналог class Component extends React.Component)
// В отличие от StatelessWidget, может вызывать setState()
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  // createState() = аналог constructor
  // Создает объект состояния для этого виджета
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Это СОСТОЯНИЕ компонента (как this.state в React)
  // При изменении этих переменных вызывается перерисовка
  DateTime _focusedDay = DateTime.now();    // Текущий день (фокус календаря)
  DateTime? _selectedDay;                   // Выбранный день (nullable = может быть null)

  // initState() = аналог componentDidMount + useEffect с пустым массивом
  // Вызывается ОДИН раз при создании компонента
  @override
  void initState() {
    super.initState(); // Обязательно вызвать super.initState()
    _selectedDay = _focusedDay; // Инициализируем выбранный день

    // Загружаем события из BLoC (аналог dispatch action)
    context.read<CalendarBloc>().add(const LoadEvents());

    // Загружаем задачи из BLoC
    context.read<TaskBloc>().add(const LoadTasks());
  }

  // Метод для обновления Home Widget (данные на домашнем экране)
  void _updateWidget(List<Event> events, List<Task> tasks) {
    // intl - библиотека для форматирования дат (как date-fns)
    final dateFormat = DateFormat('MMM dd, yyyy');

    // Преобразуем события в формат для виджета (JSON)
    final eventsData = events.map((e) => {
      'id': e.id,
      'title': e.title,
      'date': dateFormat.format(e.date),
    }).toList();

    // Преобразуем задачи в формат для виджета
    final tasksData = tasks.map((t) => {
      'id': t.id,
      'title': t.title,
      'isCompleted': t.isCompleted,
    }).toList();

    // Вызываем сервис для обновления виджета на домашнем экране
    HomeWidgetService.updateWidget(
      events: eventsData,
      tasks: tasksData,
      selectedDate: _selectedDay != null
          ? dateFormat.format(_selectedDay!)
          : 'Today',
    );
  }

  @override
  Widget build(BuildContext context) {
    // build() = аналог render()
    // Возвращает UI виджета
    // ВОЗВРАЩАЕТ Widget (НЕ HTML! Это Flutter!)
    return MultiBlocListener(
      // MultiBlocListener = слушает изменения из нескольких BLoC
      // Это как useEffect с несколькими зависимостями
      listeners: [
        // Слушаем CalendarBloc
        BlocListener<CalendarBloc, CalendarState>(
          listenWhen: (previous, current) {
            // listenWhen = аналог useEffect с условием
            // Срабатывает только если изменилось
            return previous is! CalendarLoaded || current is CalendarLoaded;
          },
          listener: (context, state) {
            // Когда CalendarLoaded - обновляем виджет
            if (state is CalendarLoaded) {
              final taskState = context.read<TaskBloc>().state;
              if (taskState is TaskLoaded) {
                _updateWidget(state.events, taskState.tasks);
              }
            }
          },
        ),
        // Слушаем TaskBloc
        BlocListener<TaskBloc, TaskState>(
          listenWhen: (previous, current) {
            return previous is! TaskLoaded || current is TaskLoaded;
          },
          listener: (context, state) {
            if (state is TaskLoaded) {
              final calendarState = context.read<CalendarBloc>().state;
              if (calendarState is CalendarLoaded) {
                _updateWidget(calendarState.events, state.tasks);
              }
            }
          },
        ),
      ],
      child: Scaffold(
        // Scaffold = базовая структура страницы (как <div class="container">)
        // Включает AppBar, Body, FloatingActionButton и т.д.
        body: SafeArea(
          // SafeArea = адаптирует контент под вырез на экране (как env(safe-area-inset))
          child: Row(
            // Row = горизонтальный контейнер (flex-direction: row)
            children: [
              // Expanded = занимает всё доступное пространство (flex: 1)
              Expanded(
                child: _CalendarWidget(
                  // Передаем данные через конструктор (как props)
                  focusedDay: _focusedDay,
                  selectedDay: _selectedDay,
                  onDaySelected: (selectedDay, focusedDay) {
                    // Callback = функция переданная из родителя (как onClick)
                    setState(() {
                      // setState() = вызывает перерисовку компонента
                      // ВСЕГДА используется для изменения состояния StatefulWidget
                      _selectedDay = selectedDay;
                      _focusedDay = focusedDay;
                    });
                    // Отправляем событие в BLoC (dispatch action)
                    context.read<CalendarBloc>().add(
                      LoadEventsByDate(selectedDay),
                    );
                    context.read<TaskBloc>().add(
                      LoadTasksByDate(selectedDay),
                    );
                  },
                  onPageChanged: (focusedDay) {
                    setState(() {
                      _focusedDay = focusedDay;
                    });
                  },
                ),
              ),
              const VerticalDivider(width: 1), // Разделитель между частями
              Expanded(child: _TodoListWidget(selectedDay: _selectedDay)),
            ],
          ),
        ),
      ),
    );
  }
}
```

---

### CalendarBloc - BLoC для календаря

```dart
// ┌─────────────────────────────────────────────────────────────┐
// │ BLoC = Business Logic Component                            │
// │ Это как useReducer + useContext в одном флаконе            │
// │                                                           │
// │ - Events: действия пользователя (как action types)          │
// │ - State: текущее состояние (как state в reducer)            │
// │ - Bloc: обработчик (как сам reducer)                        │
// └─────────────────────────────────────────────────────────────┘

// ┌─────────────────────────────────────────────────────────────┐
// │ CalendarEvent - События которые отправляются в BLoC        │
// │ (как Action types в Redux: { type: 'LOAD_EVENTS' })        │
// └─────────────────────────────────────────────────────────────┘
abstract class CalendarEvent extends Equatable {
  // Equatable = автоматически генерирует ==, hashCode, props
  // Нужно для сравнения состояний
  const CalendarEvent();

  @override
  // props = массив полей для сравнения (как dependencies в useEffect)
  List<Object?> get props => [];
}

// Конкретное событие - загрузить события
class LoadEvents extends CalendarEvent {
  const LoadEvents();
}

// Конкретное событие - загрузить события за дату
class LoadEventsByDate extends CalendarEvent {
  final DateTime date; // Параметр события (как payload в Redux)
  const LoadEventsByDate(this.date);

  @override
  List<Object?> get props => [date];
}

// Создать событие
class CreateEvent extends CalendarEvent {
  final Event event;
  const CreateEvent(this.event);

  @override
  List<Object?> get props => [event];
}

// Удалить событие
class DeleteEvent extends CalendarEvent {
  final String id;
  const DeleteEvent(this.id);

  @override
  List<Object?> get props => [id];
}

// ┌─────────────────────────────────────────────────────────────┐
// │ CalendarState - Состояние календаря                        │
// │ (как State в reducer: { events: [], loading: false })      │
// └─────────────────────────────────────────────────────────────┘
abstract class CalendarState extends Equatable {
  const CalendarState();
  @override
  List<Object?> get props => [];
}

// Начальное состояние
class CalendarInitial extends CalendarState {
  const CalendarInitial();
}

// Состояние загрузки (аналог loading: true)
class CalendarLoading extends CalendarState {
  const CalendarLoading();
}

// Состояние успеха - данные загружены
class CalendarLoaded extends CalendarState {
  final List<Event> events;        // Список событий
  final DateTime selectedDate;     // Выбранная дата

  const CalendarLoaded({
    required this.events,    // required = обязательный параметр
    required this.selectedDate,
  });

  @override
  List<Object?> get props => [events, selectedDate];
}

// Состояние ошибки
class CalendarError extends CalendarState {
  final String message;
  const CalendarError(this.message);

  @override
  List<Object?> get props => [message];
}

// ┌─────────────────────────────────────────────────────────────┐
// │ CalendarBloc - Сам BLoC                                    │
// │ (комбинация reducer + context)                             │
// └─────────────────────────────────────────────────────────────┘
class CalendarBloc extends Bloc<CalendarEvent, CalendarState> {
  // Bloc<тип событий, тип состояния>
  // Это основной класс BLoC

  final CalendarRepository _repository; // Зависимость (как useContext)

  CalendarBloc(this._repository) : super(const CalendarInitial()) {
    // super() вызывает конструктор базового класса Bloc
    // const CalendarInitial() = начальное состояние

    // register() = аналог useReducer с map of handlers
    // Регистрируем обработчики для каждого типа события
    on<LoadEvents>(_onLoadEvents);
    on<LoadEventsByDate>(_onLoadEventsByDate);
    on<CreateEvent>(_onCreateEvent);
    on<UpdateEvent>(_onUpdateEvent);
    on<DeleteEvent>(_onDeleteEvent);
    on<SyncEvents>(_onSyncEvents);
  }

  // Обработчик события LoadEvents
  Future<void> _onLoadEvents(
    LoadEvents event,        // Событие (параметр)
    Emitter<CalendarState> emit, // Функция для emission нового состояния
  ) async {
    // async/await = асинхронный код (как async/await в JS)

    // 1. Отправляем состояние загрузки
    emit(const CalendarLoading());

    // 2. Получаем данные из репозитория
    // getEvents() возвращает Either<Failure, List<Event>>
    // Either - это Result/Either из функционального программирования
    // Left = ошибка (Failure), Right = успех (Success)
    final result = await _repository.getEvents();

    // 3. Обрабатываем результат
    // fold() = аналог switch/case для Either
    result.fold(
      (failure) => emit(CalendarError(failure.message)), // Если ошибка
      (events) => emit(CalendarLoaded(                   // Если успех
        events: events,
        selectedDate: DateTime.now(),
      )),
    );
  }

  // Обработчик для загрузки по дате
  Future<void> _onLoadEventsByDate(
    LoadEventsByDate event,
    Emitter<CalendarState> emit,
  ) async {
    emit(const CalendarLoading());
    final result = await _repository.getEventsByDate(event.date);
    result.fold(
      (failure) => emit(CalendarError(failure.message)),
      (events) => emit(CalendarLoaded(
        events: events,
        selectedDate: event.date,
      )),
    );
  }

  // Обработчик создания события
  Future<void> _onCreateEvent(
    CreateEvent event,
    Emitter<CalendarState> emit,
  ) async {
    // Создаем событие в репозитории
    await _repository.createEvent(event.event);
    // После создания - перезагружаем список
    // (добавляем событие LoadEvents в очередь)
    add(const LoadEvents());
  }
}
```

---

### calendar_repository.dart - Паттерн Repository

```dart
// ┌─────────────────────────────────────────────────────────────┐
// │ Repository Pattern - паттерн для доступа к данным          │
// │ Это как API layer в frontend, но абстрагирует источник      │
// │                                                           │
// │ Плюсы:                                                    │
// │ 1. Можно менять источник данных (SQLite → API) без        │
// │    изменения кода который использует репозиторий           │
// │ 2. Легко тестировать (можно подменить datasource)         │
// │ 3. Централизованная логика работы с данными                │
// └─────────────────────────────────────────────────────────────┘

// ┌─────────────────────────────────────────────────────────────┐
// │ Абстрактный класс (интерфейс) - объявляет ЧТО делаем      │
// │ Реализация скрыта в _impl файле                            │
// │                                                           │
// │ Это как TypeScript interface:                              │
// │ interface CalendarRepository {                             │
// │   getEvents(): Promise<Either<Failure, Event[]>>           │
// │ }                                                         │
// └─────────────────────────────────────────────────────────────┘
abstract class CalendarRepository {
  // Future<Either<Failure, List<Event>>> = асинхронный Result
  // Future = Promise
  // Either<Failure, Success> = Result.Ok | Result.Err
  Future<Either<Failure, List<Event>>> getEvents();
  Future<Either<Failure, List<Event>>> getEventsByDate(DateTime date);
  Future<Either<Failure, Event>> createEvent(Event event);
  Future<Either<Failure, Event>> updateEvent(Event event);
  Future<Either<Failure, void>> deleteEvent(String id);
  Future<Either<Failure, void>> syncEvents();
  Future<Either<Failure, List<Event>>> getGoogleCalendarEvents();
  Future<Either<Failure, List<Event>>> getAppleCalendarEvents();
}

// ┌─────────────────────────────────────────────────────────────┐
// │ Either - функциональный тип для обработки ошибок            │
// │ (Result в Rust, Try в Scala)                             │
// │                                                           │
// │ Вместо try/catch используем Either:                       │
// │                                                           │
// │ try {                                                     │
// │   final events = await repository.getEvents();             │
// │   return events;  // может выбросить исключение           │
// │ } catch (e) {                                           │
// │   return Left(Failure(e.toString()));                    │
// │ }                                                        │
// │                                                           │
// │ vs                                                        │
// │                                                           │
// │ final result = await repository.getEvents();              │
// │ result.fold(                                              │
// │   (failure) => handleError(failure),                      │
// │   (events) => handleSuccess(events),                      │
// │ );                                                       │
// └─────────────────────────────────────────────────────────────┘
```

---

### event.dart - Сущность (Entity)

```dart
// ┌─────────────────────────────────────────────────────────────┐
// │ Entity - бизнес-объект (чистый Dart, без зависимостей)     │
// │                                                           │
// │ Это как TypeScript type/interface:                        │
// │ type Event = {                                            │
// │   id: string;                                             │
// │   title: string;                                          │
// │   date: Date;                                             │
// │   ...                                                     │
// │ }                                                         │
// │                                                           │
// │ В отличие от Model (DTO), Entity:                         │
// │ - Не содержит JSON/DB преобразований                      │
// │ - Имеет методы бизнес-логики (если нужно)                 │
// │ - Может использоваться в любом слое                        │
// └─────────────────────────────────────────────────────────────┘

import 'package:equatable/equatable.dart'; // Для сравнения объектов

// extends Equatable = автоматически генерирует:
// - operator ==
// - hashCode
// - toString()
// Нужно для корректной работы в BLoC (сравнение состояний)
class Event extends Equatable {
  // Все поля immutable (final) - нельзя изменять после создания
  // Это обеспечивает предсказуемость и thread-safety

  final String id;           // Уникальный идентификатор
  final String title;      // Название события
  final DateTime date;      // Дата и время события
  final String? description; // Описание (nullable = может быть null)
  final String? calendarId; // ID календаря (nullable)
  final String? googleEventId; // ID в Google Calendar (nullable)
  final String? appleEventId;  // ID в Apple Calendar (nullable)
  final bool isSynced;      // Синхронизировано ли с сервером
  final DateTime createdAt;  // Когда создано
  final DateTime updatedAt;  // Когда обновлено

  // Константный конструктор - объекты можно создавать в compile time
  // Это оптимизация для Flutter
  const Event({
    required this.id,
    required this.title,
    required this.date,
    this.description,       // nullable параметр
    this.calendarId,
    this.googleEventId,
    this.appleEventId,
    required this.isSynced,
    required this.createdAt,
    required this.updatedAt,
  });

  // copyWith() - создает копию объекта с изменениями
  // Это как spread operator в JS: { ...event, title: 'new title' }
  Event copyWith({
    String? id,
    String? title,
    DateTime? date,
    String? description,
    String? calendarId,
    String? googleEventId,
    String? appleEventId,
    bool? isSynced,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Event(
      id: id ?? this.id,           // ?? = если null, использовать this.id
      title: title ?? this.title,
      date: date ?? this.date,
      description: description ?? this.description,
      calendarId: calendarId ?? this.calendarId,
      googleEventId: googleEventId ?? this.googleEventId,
      appleEventId: appleEventId ?? this.appleEventId,
      isSynced: isSynced ?? this.isSynced,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // props = список полей для сравнения (реализация Equatable)
  @override
  List<Object?> get props => [
    id, title, date, description, calendarId,
    googleEventId, appleEventId, isSynced,
    createdAt, updatedAt,
  ];
}
```

---

## 🔧 Глоссарий

| Термин | Пояснение |
|--------|-----------|
| **Widget** | Базовый строительный блок UI (как Component в React) |
| **State** | Внутреннее состояние виджета (как useState) |
| **BLoC** | State management паттерн (как useReducer + Context) |
| **Event** | Действие пользователя или системы |
| **Emitter** | Функция для отправки нового состояния |
| **Either** | Тип для обработки ошибок (Left = ошибка, Right = успех) |
| **Repository** | Абстракция над источником данных |
| **DataSource** | Конкретная реализация доступа к данным |
| **Entity** | Бизнес-объект (чистый Dart) |
| **DI** | Dependency Injection - передача зависимостей |
| **GetIt** | Библиотека для DI во Flutter |
| **GoRouter** | Библиотека для навигации (React Router аналог) |
| **BlocProvider** | Провайдер BLoC в дереве виджетов |
| **Context** | Доступ к BLoC из виджета (как useContext) |
| **Equatable** | Трейт для сравнения объектов |
| **Future** | Асинхронная операция (Promise аналог) |
| **async/await** | Синтаксис для работы с асинхронным кодом |
| **WidgetTree** | Иерархия виджетов (как DOM tree) |
| **BuildContext** | Контекст для доступа к теме, навигации, BLoC |

---

## 📚 Полезные ресурсы

- [Flutter Docs](https://docs.flutter.dev/) - Официальная документация
- [Dart Docs](https://dart.dev/guides) - Язык Dart
- [BLoC Library](https://bloclibrary.dev/) - Документация BLoC
- [GoRouter](https://gorouter.dev/) - Навигация во Flutter
- [Clean Architecture Flutter](https://resocoder.com/2020/03/23/clean-architecture-flutter-bloc-cubit/) - туториал по архитектуре
