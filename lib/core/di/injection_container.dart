// =============================================================================
// injection_container.dart - КОНТЕЙНЕР ЗАВИСИМОСТЕЙ
// =============================================================================
// Этот файл настраивает Dependency Injection (DI) с помощью GetIt
//
// Аналогия с React:
// В React мы обычно используем Context для предоставления сервисов:
//   <UserContext.Provider value={userService}>
//     <App />
//   </UserContext.Provider>
//
// В Flutter с GetIt мы регистрируем сервисы в глобальном контейнере,
// а затем получаем их где угодно через getIt<Service>()
//
// GetIt - это Service Locator паттерн (похож на useContext в React)

import 'package:get_it/get_it.dart'; // GetIt - локатор сервисов
import 'package:supabase_flutter/supabase_flutter.dart'; // Supabase клиент
import '../utils/database_helper.dart'; // Помощник для работы с SQLite
import '../settings/presentation/bloc/locale_cubit.dart'; // Locale Cubit
import '../../features/calendar/data/datasources/event_local_datasource.dart';
import '../../features/calendar/data/datasources/event_local_datasource_impl.dart';
import '../../features/calendar/data/datasources/event_remote_datasource.dart';
import '../../features/calendar/data/datasources/event_remote_datasource_impl.dart';
import '../../features/calendar/data/repositories/calendar_repository_impl.dart';
import '../../features/calendar/domain/repositories/calendar_repository.dart';
import '../../features/calendar/presentation/bloc/calendar_bloc.dart';
import '../../features/tasks/data/datasources/task_local_datasource.dart';
import '../../features/tasks/data/datasources/task_local_datasource_impl.dart';
import '../../features/tasks/data/repositories/task_repository_impl.dart';
import '../../features/tasks/domain/repositories/task_repository.dart';
import '../../features/tasks/presentation/bloc/task_bloc.dart';

// =============================================================================
// getIt - ГЛОБАЛЬНЫЙ ЭКЗЕМПЛЯР GETIT
// =============================================================================
// final - значение нельзя изменить после присвоения (как const в JS)
// getIt работает как синглтон - один экземпляр на всё приложение
final getIt = GetIt.instance;

// =============================================================================
// initDependencies() - ИНИЦИАЛИЗАЦИЯ ВСЕХ ЗАВИСИМОСТЕЙ
// =============================================================================
// Эта функция вызывается в main() ДО запуска приложения
// Она регистрирует все сервисы, чтобы они были доступны через getIt<>()
//
// Аналог в React: createStore() из Redux - создаёт глобальное хранилище
Future<void> initDependencies() async {
  // -------------------------------------------------------------------------
  // 1. SUPABASE (Backend как сервис)
  // -------------------------------------------------------------------------
  // Supabase - это Firebase-alternative (Baas - Backend as a Service)
  // Здесь мы инициализируем клиент для работы с удалённой БД
  // Пустые строки '' означают что Supabase пока не настроен
  await Supabase.initialize(url: '', anonKey: '');

  // registerLazySingleton - регистрирует сервис который создаётся
  // ОДИН раз и затем переиспользуется
  // SupabaseClient - клиент для работы с Supabase
  getIt.registerLazySingleton<SupabaseClient>(() => Supabase.instance.client);

  // -------------------------------------------------------------------------
  // 2. DATABASE HELPER (Локальная SQLite база данных)
  // -------------------------------------------------------------------------
  // DatabaseHelper - класс-помощник для работы с локальной SQLite базой данных
  // Это как localStorage/IndexedDB в браузере, но с SQL запросами
  getIt.registerLazySingleton<DatabaseHelper>(() => DatabaseHelper());

  // -------------------------------------------------------------------------
  // 3. DATA SOURCES (Источники данных)
  // -------------------------------------------------------------------------
  // DataSource - это класс который знает как получить данные
  // Бывают двух типов:
  // - LocalDataSource - получает данные из локальной БД (SQLite)
  // - RemoteDataSource - получает данные из удалённого сервера (Supabase)

  // EventLocalDatasource - для работы с событиями календаря локально
  // () => EventLocalDatasourceImpl(getIt<DatabaseHelper>()) -
  //   создаём новый экземпляр, передавая ему DatabaseHelper
  getIt.registerLazySingleton<EventLocalDatasource>(
    () => EventLocalDatasourceImpl(getIt<DatabaseHelper>()),
  );

  // EventRemoteDatasource - для работы с событиями удалённо (Supabase)
  getIt.registerLazySingleton<EventRemoteDatasource>(
    () => EventRemoteDatasourceImpl(getIt<SupabaseClient>()),
  );

  // TaskLocalDatasource - для работы с задачами локально
  getIt.registerLazySingleton<TaskLocalDatasource>(
    () => TaskLocalDatasourceImpl(getIt<DatabaseHelper>()),
  );

  // -------------------------------------------------------------------------
  // 4. REPOSITORIES (Репозитории - обёртки над DataSources)
  // -------------------------------------------------------------------------
  // Repository - это абстракция над DataSource
  // Он скрывает детали реализации (откуда пришли данные - локально или удалённо)
  // Это как "门面模式" (Facade pattern) - единый интерфейс к разным источникам

  // CalendarRepository объединяет локальный и удалённый источники данных
  // При запросе данных: сначала пробуем локально, потом удалённо (и наоборот)
  getIt.registerLazySingleton<CalendarRepository>(
    () => CalendarRepositoryImpl(
      localDatasource: getIt<EventLocalDatasource>(),
      remoteDatasource: getIt<EventRemoteDatasource>(),
    ),
  );

  // TaskRepository работает только с локальным источником
  // (удалённый источник можно добавить позже)
  getIt.registerLazySingleton<TaskRepository>(
    () => TaskRepositoryImpl(getIt<TaskLocalDatasource>()),
  );

  // -------------------------------------------------------------------------
  // 5. BLoCs (Компоненты управления состоянием)
  // -------------------------------------------------------------------------
  // BLoC - Business Logic Component (паттерн, похожий на Redux)
  // registerFactory - регистрирует сервис который создаёт НОВЫЙ экземпляр
  // при КАЖДОМ запросе через getIt<>()
  // Это важно потому что BLoC хранит состояние (state) и не должен шариться

  // CalendarBloc - управляет состоянием календаря (события, загрузка, ошибки)
  getIt.registerFactory<CalendarBloc>(
    () => CalendarBloc(getIt<CalendarRepository>()),
  );

  // TaskBloc - управляет состоянием задач
  getIt.registerFactory<TaskBloc>(() => TaskBloc(getIt<TaskRepository>()));

  // LocaleCubit - управляет языком приложения
  getIt.registerFactory<LocaleCubit>(() => LocaleCubit());
}

// =============================================================================
// КАК ИСПОЛЬЗОВАТЬ ЗАВИСИМОСТИ
// =============================================================================
// После вызова initDependencies() все сервисы зарегистрированы в getIt
// Теперь мы можем получить любой сервис:
//
// final database = getIt<DatabaseHelper>();     // получить DatabaseHelper
// final taskBloc = getIt<TaskBloc>();            // получить TaskBloc
// final repository = getIt<TaskRepository>();      // получить TaskRepository
//
// В контексте виджета (Flutter):
// context.read<TaskBloc>()       // получил BLoC (использует getIt внутри)
// GetIt.instance<TaskBloc>()    // тоже самое но напрямую
//
// Пример в BLoC Provider (main.dart):
// BlocProvider<TaskBloc>(
//   create: (context) => getIt<TaskBloc>(),  // создаём через DI
// )
//
// Пример в виджете:
// final bloc = context.read<TaskBloc>();  // получаем BLoC
// bloc.add(LoadTasks());                 // отправляем событие
