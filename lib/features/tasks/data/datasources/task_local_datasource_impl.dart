// =============================================================================
// task_local_datasource_impl.dart - РЕАЛИЗАЦИЯ ЛОКАЛЬНОГО ИСТОЧНИКА ДАННЫХ
// =============================================================================
// Это конкретная реализация TaskLocalDatasource
// Она работает с SQLite базой данных через DatabaseHelper
//
// Структура:
//   Repository -> DataSource -> DatabaseHelper -> SQLite
//
// DataSource знает:
// - Какой использовать table name ('tasks')
// - Как конвертировать Task entity в Map для SQLite
// - Как конвертировать Map из SQLite обратно в Task

import '../../../../core/utils/database_helper.dart'; // SQLite helper
import '../../domain/entities/task.dart'; // Task entity
import 'task_local_datasource.dart'; // Абстрактный интерфейс

// =============================================================================
// TaskLocalDatasourceImpl - РЕАЛИЗАЦИЯ ДЛЯ SQLITE
// =============================================================================
// implements TaskLocalDatasource - обязывает реализовать все методы интерфейса
class TaskLocalDatasourceImpl implements TaskLocalDatasource {
  // _databaseHelper - помощник для работы с SQLite
  // Внедряется через конструктор (Dependency Injection)
  final DatabaseHelper _databaseHelper;

  TaskLocalDatasourceImpl(this._databaseHelper);

  // -------------------------------------------------------------------------
  // getTasks() - ПОЛУЧИТЬ ВСЕ ЗАДАЧИ
  // -------------------------------------------------------------------------
  @override
  Future<List<Task>> getTasks() async {
    // Получаем соединение с БД
    final db = await _databaseHelper.database;

    // db.query() - SQL запрос SELECT
    // 'tasks' - имя таблицы
    // orderBy: 'created_at DESC' - сортировка (новые первые)
    final maps = await db.query('tasks', orderBy: 'created_at DESC');

    // Преобразуем каждый Map в Task entity
    // maps.map((map) => ...) - для каждого элемента
    // .toList() - собираем обратно в List
    return maps.map((map) => _taskFromMap(map)).toList();
  }

  // -------------------------------------------------------------------------
  // getTasksByDate() - ПОЛУЧИТЬ ЗАДАЧИ ЗА КОНКРЕТНУЮ ДАТУ
  // -------------------------------------------------------------------------
  @override
  Future<List<Task>> getTasksByDate(DateTime date) async {
    final db = await _databaseHelper.database;

    // Вычисляем начало и конец дня
    // Это нужно для SQL запроса с диапазоном дат
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1)); // следующий день

    // db.query() с WHERE условием
    final maps = await db.query(
      'tasks',
      // where - SQL WHERE условие
      where: 'due_date >= ? AND due_date < ?',
      // whereArgs - параметры для ? в where
      whereArgs: [
        startOfDay.millisecondsSinceEpoch, // >= startOfDay
        endOfDay.millisecondsSinceEpoch, // < endOfDay
      ],
      orderBy: 'created_at DESC',
    );

    return maps.map((map) => _taskFromMap(map)).toList();
  }

  // -------------------------------------------------------------------------
  // getTaskById() - ПОЛУЧИТЬ ОДНУ ЗАДАЧУ ПО ID
  // -------------------------------------------------------------------------
  @override
  Future<Task?> getTaskById(String id) async {
    final db = await _databaseHelper.database;

    // db.query() с WHERE по ID
    // Возвращает список (даже если один элемент)
    final maps = await db.query('tasks', where: 'id = ?', whereArgs: [id]);

    // Если maps пустой - задача не найдена
    if (maps.isEmpty) return null;

    // Возвращаем первый (и единственный) элемент
    return _taskFromMap(maps.first);
  }

  // -------------------------------------------------------------------------
  // insertTask() - ВСТАВИТЬ НОВУЮ ЗАДАЧУ
  // -------------------------------------------------------------------------
  @override
  Future<void> insertTask(Task task) async {
    final db = await _databaseHelper.database;

    // db.insert() - SQL INSERT
    // _taskToMap(task) - преобразуем Task в Map для SQLite
    await db.insert('tasks', _taskToMap(task));
  }

  // -------------------------------------------------------------------------
  // updateTask() - ОБНОВИТЬ СУЩЕСТВУЮЩУЮ ЗАДАЧУ
  // -------------------------------------------------------------------------
  @override
  Future<void> updateTask(Task task) async {
    final db = await _databaseHelper.database;

    // db.update() - SQL UPDATE
    // Обновляем запись где id = task.id
    await db.update(
      'tasks',
      _taskToMap(task),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  // -------------------------------------------------------------------------
  // deleteTask() - УДАЛИТЬ ЗАДАЧУ
  // -------------------------------------------------------------------------
  @override
  Future<void> deleteTask(String id) async {
    final db = await _databaseHelper.database;

    // db.delete() - SQL DELETE
    await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }

  // -------------------------------------------------------------------------
  // getUnsyncedTasks() - ПОЛУЧИТЬ НЕСИНХРОНИЗИРОВАННЫЕ ЗАДАЧИ
  // -------------------------------------------------------------------------
  // Используется для синхронизации с удалённым сервером
  @override
  Future<List<Task>> getUnsyncedTasks() async {
    final db = await _databaseHelper.database;

    // Выбираем все задачи где is_synced = 0 (false)
    final maps = await db.query(
      'tasks',
      where: 'is_synced = ?',
      whereArgs: [0], // 0 = false в SQLite
    );

    return maps.map((map) => _taskFromMap(map)).toList();
  }

  // -------------------------------------------------------------------------
  // _taskFromMap() - ПРЕОБРАЗОВАТЬ MAP ИЗ SQLITE В TASK ENTITY
  // -------------------------------------------------------------------------
  // SQLite хранит данные как Map<String, dynamic>
  // Нам нужно превратить это в Domain Entity Task
  //
  // Особенности SQLite:
  // - BOOLEAN хранится как INTEGER (0 или 1)
  // - DATE/DATETIME хранится как INTEGER (millisecondsSinceEpoch)
  Task _taskFromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'] as String,
      title: map['title'] as String,

      // SQLite: INTEGER 0 или 1 -> Dart: bool
      // (map['is_completed'] as int) == 1  -> true если 1, false если 0
      isCompleted: (map['is_completed'] as int) == 1,

      // due_date может быть NULL в базе
      // поэтому проверяем: if not null -> parse timestamp
      dueDate: map['due_date'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['due_date'] as int)
          : null,

      // is_synced: INTEGER -> bool
      isSynced: (map['is_synced'] as int) == 1,

      // timestamps всегда NOT NULL
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at'] as int),
    );
  }

  // -------------------------------------------------------------------------
  // _taskToMap() - ПРЕОБРАЗОВАТЬ TASK ENTITY В MAP ДЛЯ SQLITE
  // -------------------------------------------------------------------------
  // Обратная операция: Task -> Map<String, dynamic>
  // Используется для INSERT и UPDATE запросов
  Map<String, dynamic> _taskToMap(Task task) {
    return {
      'id': task.id,
      'title': task.title,

      // Dart: bool -> SQLite: INTEGER (0 или 1)
      'is_completed': task.isCompleted ? 1 : 0,

      // DateTime? -> INTEGER (millisecondsSinceEpoch)
      // Если null - SQLite сам поставит NULL
      'due_date': task.dueDate?.millisecondsSinceEpoch,

      'is_synced': task.isSynced ? 1 : 0,
      'created_at': task.createdAt.millisecondsSinceEpoch,
      'updated_at': task.updatedAt.millisecondsSinceEpoch,
    };
  }
}

// =============================================================================
// ПРИМЕР SQL ЗАПРОСОВ
// =============================================================================
// SQLite запросы эквивалентные методам:
//
// SELECT * FROM tasks ORDER BY created_at DESC;
//   -> db.query('tasks', orderBy: 'created_at DESC')
//
// SELECT * FROM tasks WHERE due_date >= ? AND due_date < ?;
//   -> db.query('tasks', where: 'due_date >= ? AND due_date < ?',
//                whereArgs: [startEpoch, endEpoch])
//
// SELECT * FROM tasks WHERE id = ?;
//   -> db.query('tasks', where: 'id = ?', whereArgs: ['123'])
//
// INSERT INTO tasks VALUES (?, ?, ...);
//   -> db.insert('tasks', taskMap)
//
// UPDATE tasks SET title = ? WHERE id = ?;
//   -> db.update('tasks', taskMap, where: 'id = ?', whereArgs: ['123'])
//
// DELETE FROM tasks WHERE id = ?;
//   -> db.delete('tasks', where: 'id = ?', whereArgs: ['123'])
