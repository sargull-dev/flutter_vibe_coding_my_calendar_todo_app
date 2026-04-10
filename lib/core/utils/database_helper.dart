// =============================================================================
// database_helper.dart - ПОМОЩНИК ДЛЯ РАБОТЫ С SQLITE БАЗОЙ ДАННЫХ
// =============================================================================
// Этот класс управляет соединением с SQLite базой данных
//
// SQLite - это локальная реляционная база данных
// Данные хранятся в файле на устройстве пользователя
//
// Аналогия с React:
// В браузере мы используем:
// - localStorage - для простых key-value пар (строки)
// - IndexedDB - для структурированных данных (объекты, массивы)
// - SQLite (через плагин) - для SQL запросов во Flutter
//
// В React Web:
//   // localStorage
//   localStorage.setItem('theme', 'dark');
//   const theme = localStorage.getItem('theme');
//
//   // IndexedDB (через idb library)
//   const db = await openDB('mydb', 1, {
//     upgrade(db) { db.createObjectStore('tasks'); }
//   });
//
// В Flutter:
//   final db = await databaseHelper.database;
//   await db.query('tasks');
//
// ОСНОВНЫЕ ОПЕРАЦИИ SQL ВО FLUTTER (sqflite):
//   db.query()   - SELECT
//   db.insert()   - INSERT
//   db.update()   - UPDATE
//   db.delete()   - DELETE

import 'package:sqflite/sqflite.dart'; // SQLite для Flutter
import 'package:path/path.dart'; // Для join пути к файлу

// =============================================================================
// DatabaseHelper - УПРАВЛЕНИЕ БАЗОЙ ДАННЫХ
// =============================================================================
class DatabaseHelper {
  // -------------------------------------------------------------------------
  // КОНСТАНТЫ
  // -------------------------------------------------------------------------
  static const String _databaseName = 'calendar_todo.db'; // Имя файла БД
  static const int _databaseVersion = 1; // Версия схемы

  // -------------------------------------------------------------------------
  // ПРИВАТНОЕ ПОЛЕ
  // -------------------------------------------------------------------------
  // Database? - nullable (может быть null)
  // _database - кэш соединения (синглтон)
  static Database? _database;

  // -------------------------------------------------------------------------
  // get database - ПОЛУЧИТЬ СОЕДИНЕНИЕ С БД
  // -------------------------------------------------------------------------
  // Это геттер (публичное свойство)
  // ??= - если _database == null, выполнить присваивание
  // async - асинхронный, потому что открытие БД может занять время
  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!; // ! - утверждаем что не null (уже инициализировали)
  }

  // -------------------------------------------------------------------------
  // _initDatabase() - ИНИЦИАЛИЗАЦИЯ БАЗЫ ДАННЫХ
  // -------------------------------------------------------------------------
  Future<Database> _initDatabase() async {
    // getDatabasesPath() - путь к папке где хранятся базы данных
    // На Android: /data/data/com.example.app/databases/
    // На iOS: ~/Library/Application Support/
    final dbPath = await getDatabasesPath();

    // join() - объединяет пути с учётом разделителей ОС
    // dbPath + '/' + databaseName
    final path = join(dbPath, _databaseName);

    // openDatabase() - открывает (или создаёт) базу данных
    return await openDatabase(
      path, // Полный путь к файлу
      version: _databaseVersion, // Версия для миграций
      onCreate: _onCreate, // Колбэк при первом создании
    );
  }

  // -------------------------------------------------------------------------
  // _onCreate() - СОЗДАНИЕ ТАБЛИЦ
  // -------------------------------------------------------------------------
  // Вызывается автоматически если база данных создаётся впервые
  // Здесь создаём все необходимые таблицы
  Future<void> _onCreate(Database db, int version) async {
    // db.execute() - выполняет SQL запрос без возврата данных

    // -------------------------------------------------------------------------
    // ТАБЛИЦА СОБЫТИЙ КАЛЕНДАРЯ
    // -------------------------------------------------------------------------
    await db.execute('''
      CREATE TABLE events (
        id TEXT PRIMARY KEY,              -- Текстовый ID (UUID)
        title TEXT NOT NULL,             -- Название (обязательно)
        date INTEGER NOT NULL,           -- Дата (timestamp, обязательно)
        description TEXT,                -- Описание (опционально)
        calendar_id TEXT,                -- ID календаря (nullable)
        google_event_id TEXT,            -- ID в Google Calendar
        apple_event_id TEXT,             -- ID в Apple Calendar
        is_synced INTEGER NOT NULL DEFAULT 0,  -- Синхронизировано (0=false)
        created_at INTEGER NOT NULL,     -- Время создания
        updated_at INTEGER NOT NULL      -- Время обновления
      )
    ''');

    // -------------------------------------------------------------------------
    // ТАБЛИЦА ЗАДАЧ
    // -------------------------------------------------------------------------
    await db.execute('''
      CREATE TABLE tasks (
        id TEXT PRIMARY KEY,              -- Уникальный ID
        title TEXT NOT NULL,              -- Название задачи
        is_completed INTEGER NOT NULL DEFAULT 0,  -- Выполнена? (0/1)
        due_date INTEGER,                 -- Срок (timestamp, nullable)
        is_synced INTEGER NOT NULL DEFAULT 0,    -- Синхронизировано?
        created_at INTEGER NOT NULL,      -- Создано
        updated_at INTEGER NOT NULL       -- Обновлено
      )
    ''');

    // -------------------------------------------------------------------------
    // ТАБЛИЦА ОЧЕРЕДИ СИНХРОНИЗАЦИИ (OFFLINE-FIRST)
    // -------------------------------------------------------------------------
    // Хранит операции которые нужно синхронизировать когда будет интернет
    await db.execute('''
      CREATE TABLE sync_queue (
        id TEXT PRIMARY KEY,              -- ID записи в очереди
        entity_id TEXT NOT NULL,          -- ID сущности (event/task)
        entity_type TEXT NOT NULL,        -- Тип ('event' или 'task')
        operation TEXT NOT NULL,          -- Операция ('create'/'update'/'delete')
        created_at INTEGER NOT NULL,      -- Когда добавлено
        retry_count INTEGER NOT NULL DEFAULT 0  -- Счётчик попыток
      )
    ''');
  }
}

// =============================================================================
// ТИПЫ ДАННЫХ SQLITE
// =============================================================================
// SQLite ВОЗДУЕТ:
//   INTEGER - целые числа (включая BOOLEAN)
//   REAL    - числа с плавающей точкой
//   TEXT    - строки
//   BLOB    - бинарные данные
//   NULL    - отсутствие значения
//
// ВО FLUTTER (sqflite) INTEGER используется для:
//   bool (0 или 1)
//   DateTime (millisecondsSinceEpoch)
//
// ПРЕОБРАЗОВАНИЯ:
//   Dart bool -> SQLite INTEGER:  true=1, false=0
//   SQLite INTEGER -> Dart bool:   0=false, 1=true
//   Dart DateTime -> SQLite INTEGER: millisecondsSinceEpoch
//   SQLite INTEGER -> Dart DateTime: fromMillisecondsSinceEpoch()
//
// ПРИМЕР:
//   // Dart
//   final isCompleted = true;
//   final dueDate = DateTime.now();
//
//   // SQLite (Map<String, dynamic>)
//   {
//     'is_completed': 1,              // true -> 1
//     'due_date': dueDate.millisecondsSinceEpoch,  // DateTime -> int
//   }
//
//   // Обратно
//   final isCompleted = (map['is_completed'] as int) == 1;  // 1 -> true
//   final dueDate = DateTime.fromMillisecondsSinceEpoch(map['due_date'] as int);
