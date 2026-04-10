---
name: flutter-test
description: Написание тестов для Flutter приложений (unit, widget, integration)
license: MIT
compatibility: opencode
metadata:
  audience: developers
  workflow: testing
---

## Что я делаю

- Пишу unit тесты для BLoC/Cubit и Use Cases
- Пишу widget тесты для UI компонентов
- Пишу integration тесты для критических пользовательских сценариев
- Создаю моки для зависимостей с помощью mocktail

## Когда использовать

Используйте когда нужно написать или проверить тесты в Flutter проекте.

## Структура тестов

### Unit тесты (bloc/test)

```
test/features/tasks/bloc/
├── tasks_bloc_test.dart
├── tasks_event_test.dart
└── tasks_state_test.dart
```

### Widget тесты

```
test/features/tasks/widgets/
├── task_list_widget_test.dart
└── task_item_widget_test.dart
```

### Integration тесты

```
integration_test/
└── app_test.dart
```

## Рекомендации

- Использовать Arrange-Act-Assert паттерн
- Называть тесты понятно: `shouldDoSomethingWhenCondition`
- Использовать group() для группировки related тестов
- Мокать внешние зависимости (API, БД)
- Стремиться к высокому покрытию domain и data слоёв