# AGENTS.md

## Flutter Project

Single-package Flutter application (Flutter 3.11+, Dart 3.11+).

## Commands

- `flutter run` - Run the app
- `flutter analyze` - Run linter and static analysis (not `dart analyze`)
- `flutter test` - Run tests
- `flutter build apk` / `flutter build ios` - Build for platform

## Language

- Всегда общаться на русском языке, независимо от языка запроса пользователя

## Notes

- Entry point: `lib/main.dart`
- Uses `flutter_lints` for linting (configured in `analysis_options.yaml`)
- Android, iOS, web, macOS, Linux, Windows platforms included

## Configuration

- При работе с файлом `opencode.jsonc` опираться на схему `https://opencode.ai/config.json`
- Для изменения настроек конфигурации обращаться к https://opencode.ai/docs
- Использовать документацию для проверки актуальных форматов и опций

## Архитектура

- Использовать Clean Architecture с организацией по фичам (Feature-first)
- Структура: `lib/core/`, `lib/features/`, `lib/shared/`
- Каждая фича содержит: `data/`, `domain/`, `presentation/`

## State Management

- Использовать flutter_bloc для управления состоянием
- Использовать Cubit для простых состояний (экранные)
- Bloc - для сложных событийных сценариев
- Состояния должны быть неизменяемыми (immutable)
- Использовать Freezed для генерации состояний и событий

## Supabase

- Использовать Supabase для аутентификации и базы данных
- Использовать официальный пакет `supabase_flutter`
- Все запросы к Supabase через репозитории
- Обработка ошибок через Either<Failure, Success> из Dartz

## Навигация

- Использовать GoRouter для маршрутизации
- Настройка deep linking для всех маршрутов
- Типизированные маршруты (GoRouteData)

## Dependency Injection

- Использовать GetIt для DI
- Singleton для сервисов и репозиториев
- Factory для BLoC/Cubit и Use Cases
- Lazy registration для отложенной инициализации

## Home Screen Widgets

- Использовать пакет `home_widget` для кроссплатформенных виджетов
- Реализовать Platform Channels для связи с нативным кодом
- Сохранение данных через SharedPreferences для виджетов

## Календари

- Google Calendar API через `google_sign_in` + REST API
- Apple Calendar через `device_calendar` пакет
- Синхронизация данных в локальную БД (Supabase)

## Работа с MCP

- Для поиска документации Flutter/Dart использовать `Context7` MCP
- Для поиска пакетов на pub.dev использовать `pub-dev` MCP
- При запросах о документации добавлять "use context7" или "use pub-dev"

## Проект: Calendar + Todo App

- Flutter мобильное приложение (iOS + Android)
- Локальная БД (sqflite) + синхронизация с Supabase
- Offline-first подход с очередью синхронизации
- Google Calendar API через OAuth 2.0
- Apple Calendar через device_calendar
- Интерактивный Home Widget (через Platform Channels)
- Widget layout: слева календарь, справа todo с чекбоксами

## План реализации

| Этап | Описание |
|------|----------|
| 1 | Архитектура + зависимости |
| 2 | Модели данных (Event, Task, SyncRecord) + локальная БД |
| 3 | Репозитории (Calendar, Task) + синхронизация |
| 4 | UI (календарь, задачи, настройки) |
| 5 | Home Widget (Android/iOS, интерактивный) |
| 6 | Тестирование и сборка |

## Соглашения по коду

- Использовать const конструкторы где возможно
- Использовать trailing commas для форматирования
- Избегать глубокой вложенности виджетов (max 3-4 уровня)
- Использовать приватные классы виджетов (`_WidgetName`)
- Называть файлы snake_case: `task_model.dart`, `calendar_page.dart`
- Называть классы PascalCase: `TaskModel`, `CalendarPage`