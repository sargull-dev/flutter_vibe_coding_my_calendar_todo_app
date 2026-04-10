---
name: flutter-code-gen
description: Генерация Flutter кода с использованием Clean Architecture и flutter_bloc
license: MIT
compatibility: opencode
metadata:
  audience: developers
  workflow: coding
---

## Что я делаю

- Генерирую код по паттернам Clean Architecture
- Создаю BLoC/Cubit с событиями и состояниями
- Генерирую модели с Freezed
- Создаю репозитории и data sources
- Использую GetIt для dependency injection

## Когда использовать

Используйте когда нужно создать новую фичу или компонент в Flutter приложении.

## Пример структуры файла

```
lib/features/tasks/
├── data/
│   ├── datasources/
│   ├── models/
│   └── repositories/
├── domain/
│   ├── entities/
│   ├── repositories/
│   └── usecases/
├── presentation/
│   ├── bloc/
│   ├── pages/
│   └── widgets/
└── tasks.dart (export barrel)
```

## Рекомендации по генерации

- Всегда создавать модели с Freezed для immutability
- Использовать Equatable для сравнения состояний
- Разделять data, domain и presentation слои
- Создавать абстрактные классы репозиториев в domain слое
- Реализовывать репозитории в data слое