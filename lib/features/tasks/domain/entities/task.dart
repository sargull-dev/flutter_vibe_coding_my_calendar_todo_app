// =============================================================================
// task.dart - СУЩНОСТЬ ЗАДАЧИ (DOMAIN ENTITY)
// =============================================================================
// Entity (Сущность) - это бизнес-объект который представляет задачу
// Он НЕ знает как хранится в базе данных или как передаётся по сети
//
// Аналогия с React/TypeScript:
// В React + TypeScript мы бы написали:
//
//   interface Task {
//     id: string;
//     title: string;
//     isCompleted: boolean;
//     dueDate: Date | null;
//     isSynced: boolean;
//     createdAt: Date;
//     updatedAt: Date;
//   }
//
// Во Flutter:
//   class Task extends Equatable { ... }
//
// Главное отличие от Model (DTO):
// - Entity содержит ТОЛЬКО бизнес-данные
// - Entity НЕ содержит логики сериализации (toJson, fromJson)
// - Entity НЕ зависит от внешних библиотек (только от Equatable)
//
// Model (Data layer) преобразуется в Entity и обратно:
//   Model (SQLite/JSON) <-> Entity (Domain)

import 'package:equatable/equatable.dart'; // Для сравнения объектов

// =============================================================================
// Task - СУЩНОСТЬ ЗАДАЧИ
// =============================================================================
// extends Equatable - автоматически генерирует ==, hashCode, toString
// Без него сравнение по ссылке, не по содержимому!
class Task extends Equatable {
  // -------------------------------------------------------------------------
  // ПОЛЯ (PROPERTIES)
  // -------------------------------------------------------------------------
  final String id; // Уникальный идентификатор
  final String title; // Название задачи
  final bool isCompleted; // Выполнена ли задача
  final DateTime? dueDate; // Срок выполнения (nullable)
  final bool isSynced; // Синхронизирована ли с сервером
  final DateTime createdAt; // Дата создания
  final DateTime updatedAt; // Дата последнего изменения

  // -------------------------------------------------------------------------
  // КОНСТРУКТОР
  // -------------------------------------------------------------------------
  // const конструктор - оптимизация для Flutter
  // required - параметр обязателен
  const Task({
    required this.id,
    required this.title,
    required this.isCompleted,
    this.dueDate, // необязательный (?)
    required this.isSynced,
    required this.createdAt,
    required this.updatedAt,
  });

  // -------------------------------------------------------------------------
  // copyWith() - ИММУТАБЕЛЬНОЕ ОБНОВЛЕНИЕ
  // -------------------------------------------------------------------------
  // Это АНАЛОГ spread оператора в JavaScript:
  //   const updatedTask = { ...task, title: 'New title' };
  //
  // copyWith создаёт НОВЫЙ объект с обновлёнными полями
  // Оригинальный объект НЕ изменяется (immutability)
  //
  // Параметры:
  //   Все параметры опциональны (?)
  //   Если параметр передан - используется его значение
  //   Если параметр НЕ передан - используется значение из this (оригинал)
  Task copyWith({
    String? id,
    String? title,
    bool? isCompleted,
    DateTime?
    dueDate, // Note: nullable, cannot distinguish "not set" from "set to null"
    bool? isSynced,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
      dueDate: dueDate ?? this.dueDate,
      isSynced: isSynced ?? this.isSynced,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // -------------------------------------------------------------------------
  // props - СПИСОК ПОЛЕЙ ДЛЯ СРАВНЕНИЯ
  // -------------------------------------------------------------------------
  // Equatable использует props для:
  // 1. Сравнения двух объектов (==)
  // 2. Определения изменилось ли состояние (нужно ли перерисовывать)
  //
  // Если два Task имеют одинаковые props -> они равны
  @override
  List<Object?> get props => [
    id,
    title,
    isCompleted,
    dueDate,
    isSynced,
    createdAt,
    updatedAt,
  ];
}

// =============================================================================
// ПРИМЕРЫ ИСПОЛЬЗОВАНИЯ
// =============================================================================
// 1. Создание новой задачи
//    final task = Task(
//      id: '123',
//      title: 'Купить молоко',
//      isCompleted: false,
//      dueDate: DateTime.now().add(Duration(days: 1)),
//      isSynced: false,
//      createdAt: DateTime.now(),
//      updatedAt: DateTime.now(),
//    );
//
// 2. Иммутабельное обновление (toggle completion)
//    final updatedTask = task.copyWith(
//      isCompleted: !task.isCompleted,
//      updatedAt: DateTime.now(),
//    );
//
// 3. Сравнение (используется BLoC для проверки изменений)
//    final task1 = Task(...);
//    final task2 = Task(...);
//    if (task1 == task2) {  // Сработает благодаря Equatable
//      print('Задачи одинаковые');
//    }
//
// 4. Проверка равенства в тестах
//    expect(task, equals(expectedTask));  // Работает с Equatable
