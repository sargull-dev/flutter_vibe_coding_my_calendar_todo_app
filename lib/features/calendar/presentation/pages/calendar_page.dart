// =============================================================================
// calendar_page.dart - СТРАНИЦА КАЛЕНДАРЯ
// =============================================================================
// Этот файл содержит страницу календаря с отображением событий
// Страница = это полноэкранный виджет (как Page Component в React)

// Flutter Material Design библиотека
// Material = система дизайна Google (как Bootstrap, но от Google)
import 'package:flutter/material.dart';

// flutter_bloc - для работы с BLoC (State Management)
// Это как useSelector + useDispatch в Redux
import 'package:flutter_bloc/flutter_bloc.dart';

// table_calendar - популярная библиотека для отображения календаря
// Позволяет отображать месяц/неделю с событиями
import 'package:table_calendar/table_calendar.dart';

// Импорт Entity (сущности) Event
// Entity = бизнес-объект (чистый Dart класс без зависимостей от Flutter)
import '../../domain/entities/event.dart';

// Импорт BLoC для управления состоянием календаря
import '../bloc/calendar_bloc.dart';

// Events - действия которые может вызвать пользователь (нажатие кнопки и т.д.)
import '../bloc/calendar_event.dart';

// State - текущее состояние страницы (загрузка, данные, ошибка)
import '../bloc/calendar_state.dart';

// =============================================================================
// StatefulWidget - ВИДЖЕТ СО СОСТОЯНИЕМ
// =============================================================================
// StatefulWidget = виджет КОТОРЫЙ МОЖЕТ менять своё состояние
// Это как class Component extends React.Component в React (не functional component)

// StatelessWidget = виджет БЕЗ состояния (чистый UI, как functional component)
// StatefulWidget = виджет С состоянием (может менять данные и перерисовываться)

// В React:
// class CalendarPage extends React.Component {
//   state = { events: [], selectedDay: new Date() }
//   componentDidMount() { this.loadEvents() }
//   render() { return <div>...</div> }
// }

// В Flutter:
// class CalendarPage extends StatefulWidget {
//   State createState() => _CalendarPageState();
// }
// class _CalendarPageState extends State<CalendarPage> {
//   DateTime _selectedDay = DateTime.now();
//   void initState() { context.read<CalendarBloc>().add(LoadEvents()); }
//   Widget build(context) { return ... }
// }
class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  // createState() - создаёт объект State для этого виджета
  // Вызывается ОДИН раз при первом отображении виджета
  // Это как constructor в React классе
  State<CalendarPage> createState() => _CalendarPageState();
}

// =============================================================================
// _CalendarPageState - СОСТОЯНИЕ СТРАНИЦЫ
// =============================================================================
// Название с _ (underscore) делает класс приватным в Dart
// Это как export default в React, но наоборот - класс виден только в этом файле
class _CalendarPageState extends State<CalendarPage> {
  // DateTime - класс для работы с датами и временем
  // Это как new Date() в JavaScript, но с дополнительными методами
  DateTime _focusedDay =
      DateTime.now(); // Текущий день (день на который смотрит пользователь)

  // DateTime? с ? = nullable тип (может быть null)
  // Это как Date | null в TypeScript
  DateTime? _selectedDay; // Выбранный пользователем день

  // CalendarFormat - формат отображения календаря (месяц, неделя, 2 недели)
  // Enum (перечисление) из библиотеки table_calendar
  CalendarFormat _calendarFormat = CalendarFormat.month;

  // =============================================================================
  // initState() - ЖИЗНЕННЫЙ ЦИКЛ ВИДЖЕТА (аналог componentDidMount)
  // =============================================================================
  // initState() вызывается ОДИН раз при создании State объекта
  // Это происходит ПЕРЕ первым build()
  // Используется для: загрузки данных, подписки на события, инициализации
  @override
  void initState() {
    // super.initState() - ОБЯЗАТЕЛЬНО вызываем конструктор родительского класса
    // Без этого приложение может крашнуться
    super.initState();

    // Инициализируем выбранный день текущим днём
    _selectedDay = _focusedDay;

    // context.read<CalendarBloc>() - получаем BLoC из контекста
    // Это как useSelector() в Redux - получаем доступ к store
    // .add() - отправляем событие в BLoC (это как dispatch в Redux)
    // LoadEvents() - событие которое говорит BLoC загрузить события
    context.read<CalendarBloc>().add(const LoadEvents());
  }

  // =============================================================================
  // build() - РЕНДЕР ВИДЖЕТА (аналог render())
  // =============================================================================
  // build() вызывается Flutter каждый раз когда нужно перерисовать виджет
  // Это происходит при:
  // - Изменении состояния (setState())
  // - Изменении родительского виджета
  // - Изменении темы
  @override
  Widget build(BuildContext context) {
    // Scaffold - базовая структура страницы Material Design
    // Это как <div className="container"> в HTML
    // Scaffold включает: AppBar, Body, FloatingActionButton, BottomNavigationBar и т.д.
    return Scaffold(
      // AppBar - верхняя панель приложения (как Header в вебе)
      appBar: AppBar(
        // title - текст в AppBar
        title: const Text('Calendar'),

        // centerTitle - центрировать заголовок
        centerTitle: true,
      ),

      // body - основное содержимое страницы
      // BlocBuilder - виджет который СТРОИТ UI на основе состояния BLoC
      // Это как useSelector() в Redux - автоматически перерисовывается при изменении store
      body: BlocBuilder<CalendarBloc, CalendarState>(
        // builder - функция которая получает context и state
        // И возвращает виджет (UI)
        builder: (context, state) {
          // state - текущее состояние из BLoC
          // Это как useSelector((store) => store.calendar) в Redux

          // Инициализируем пустой список событий по умолчанию
          List<Event> events = [];

          // Если состояние "загружено" - берём события из него
          // Это как: if (state.status === 'loaded') { events = state.events }
          if (state is CalendarLoaded) {
            events = state.events;
          }

          // Возвращаем Column - вертикальный контейнер
          // Это как display: flex; flex-direction: column в CSS
          return Column(
            children: [
              // TableCalendar - виджет календаря из библиотеки table_calendar
              // Это наш основной компонент для отображения календаря
              TableCalendar<Event>(
                // firstDay/lastDay - границы выбора дат
                // UTC - всемирное координированное время (аналог ISO строки в JS)
                firstDay: DateTime.utc(2020, 1, 1),
                lastDay: DateTime.utc(2030, 12, 31),

                // focusedDay - день который сейчас показывает календарь
                focusedDay: _focusedDay,

                // selectedDayPredicate - функция определяющая выбранный день
                // isSameDay() - проверяет равны ли две даты (без учёта времени)
                selectedDayPredicate: (day) => isSameDay(_selectedDay, day),

                // calendarFormat - формат отображения (месяц/неделя)
                calendarFormat: _calendarFormat,

                // eventLoader - функция которая возвращает события для дня
                // Вызывается для КАЖДОГО дня при отображении
                // Возвращает список событий которые произойдут в этот день
                eventLoader: (day) {
                  // Filter: оставляем только события с совпадающей датой
                  return events.where((event) {
                    return isSameDay(event.date, day);
                  }).toList();
                },

                // onDaySelected - колбэк при выборе дня
                // Вызывается когда пользователь тапает на день
                onDaySelected: (selectedDay, focusedDay) {
                  // setState() - говорит Flutter что состояние изменилось
                  // После вызова setState() автоматически вызывается build()
                  // Это как this.setState({ selectedDay, focusedDay }) в React
                  if (!isSameDay(_selectedDay, selectedDay)) {
                    setState(() {
                      _selectedDay = selectedDay;
                      _focusedDay = focusedDay;
                    });

                    // Отправляем событие в BLoC для загрузки событий за этот день
                    // Это как dispatch({ type: 'LOAD_EVENTS_BY_DATE', payload: selectedDay })
                    context.read<CalendarBloc>().add(
                      LoadEventsByDate(selectedDay),
                    );
                  }
                },

                // onFormatChanged - при изменении формата (месяц/неделя)
                onFormatChanged: (format) {
                  if (_calendarFormat != format) {
                    setState(() {
                      _calendarFormat = format;
                    });
                  }
                },

                // onPageChanged - при прокрутке календаря (смена месяца/недели)
                onPageChanged: (focusedDay) {
                  _focusedDay = focusedDay;
                },

                // calendarStyle - стилизация календаря
                calendarStyle: const CalendarStyle(
                  // todayDecoration - стиль для текущего дня
                  todayDecoration: BoxDecoration(
                    color:
                        Colors.blue, // Синий цвет (как CSS: background-color)
                    shape: BoxShape.circle, // Круглая форма
                  ),
                  // selectedDecoration - стиль для выбранного дня
                  selectedDecoration: BoxDecoration(
                    color: Colors.deepPurple, // Фиолетовый цвет
                    shape: BoxShape.circle,
                  ),
                ),
              ),

              const SizedBox(height: 8), // Отступ (8 пикселей)
              // Expanded - занимает всё оставшееся пространство
              // Это как flex: 1 в CSS flexbox
              Expanded(child: _buildEventsList(state)),
            ],
          );
        },
      ),

      // floatingActionButton - плавающая кнопка добавления
      // Это как Fixed Button в Material Design
      floatingActionButton: FloatingActionButton(
        // onPressed - обработчик нажатия (аналог onClick)
        onPressed: () => _showAddEventDialog(context),
        child: const Icon(Icons.add), // Icons.add = иконка "+"
      ),
    );
  }

  // =============================================================================
  // _buildEventsList - ВСПОМОГАТЕЛЬНЫЙ МЕТОД ДЛЯ UI
  // =============================================================================
  // Приватный метод (с _) виден только внутри этого класса
  // Используем для разделения логики рендеринга
  Widget _buildEventsList(CalendarState state) {
    // Состояние загрузки - показываем индикатор
    if (state is CalendarLoading) {
      // CircularProgressIndicator - крутящийся индикатор загрузки
      // Это как Skeleton Loader в React
      return const Center(child: CircularProgressIndicator());
    }

    // Состояние ошибки - показываем сообщение об ошибке
    if (state is CalendarError) {
      // Center - центрирует дочерний виджет
      // Text - текстовый виджет (аналог <span> или <div>)
      return Center(child: Text(state.message));
    }

    // Состояние успеха с событиями - показываем список
    if (state is CalendarLoaded) {
      // Проверяем что список не пустой
      if (state.events.isEmpty) {
        return const Center(child: Text('No events for this day'));
      }

      // ListView.builder - эффективный список с виртуализацией
      // Это как Virtual List в React (react-window, react-virtual)
      // Не создаёт все элементы сразу, а только видимые
      return ListView.builder(
        // itemCount - количество элементов
        itemCount: state.events.length,

        // itemBuilder - функция создающая виджет для каждого элемента
        // Аналог map с index в React: {events.map((event, i) => <EventItem key={i} />)}
        itemBuilder: (context, index) {
          final event = state.events[index];

          // Card - карточка в стиле Material Design
          // Это как div с box-shadow и border-radius
          return Card(
            child: ListTile(
              // leading - виджет слева от текста
              leading: const Icon(Icons.event),

              // title - основной текст
              title: Text(event.title),

              // subtitle - дополнительный текст под основным
              subtitle: event.description != null
                  ? Text(event.description!)
                  : null,

              // trailing - виджет справа
              trailing: IconButton(
                icon: const Icon(Icons.delete),
                onPressed: () {
                  // Удаляем событие через BLoC
                  context.read<CalendarBloc>().add(DeleteEvent(event.id));
                },
              ),
            ),
          );
        },
      );
    }

    // Fallback - возвращаем пустой виджет если ничего не подошло
    return const SizedBox.shrink();
  }

  // =============================================================================
  // _showAddEventDialog - ДИАЛОГ СОЗДАНИЯ СОБЫТИЯ
  // =============================================================================
  // showDialog - встроенная функция Flutter для показа диалогов
  void _showAddEventDialog(BuildContext context) {
    // TextEditingController - контроллер для TextField
    // Управляет текстом в поле ввода (как useState в React)
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();

    // showDialog - показывает модальное окно
    // Builder паттерн для создания виджета диалога
    showDialog(
      context: context,
      builder: (dialogContext) {
        // AlertDialog - диалог с заголовком, контентом и кнопками
        return AlertDialog(
          title: const Text('Add Event'),
          content: Column(
            // mainAxisSize: MainAxisSize.min - занимает минимум места
            // Column будет высотой с свой контент (как inline-block)
            mainAxisSize: MainAxisSize.min,
            children: [
              // TextField - поле ввода текста
              // Это как <input type="text"> в HTML
              TextField(
                controller: titleController, // Привязываем контроллер
                decoration: const InputDecoration(
                  labelText: 'Title',
                  border: OutlineInputBorder(), // Обводка как у полей ввода
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3, // Многострочное поле (как <textarea>)
              ),
            ],
          ),
          // actions - кнопки внизу диалога
          actions: [
            // TextButton - текстовая кнопка (как Ghost button в CSS)
            TextButton(
              onPressed: () => Navigator.pop(dialogContext), // Закрыть диалог
              child: const Text('Cancel'),
            ),
            // FilledButton - заполненная кнопка (Primary button)
            FilledButton(
              onPressed: () {
                if (titleController.text.isNotEmpty) {
                  // Создаём новый объект Event
                  final event = Event(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    title: titleController.text,
                    date: _selectedDay ?? DateTime.now(),
                    description: descriptionController.text.isEmpty
                        ? null
                        : descriptionController.text,
                    isSynced: false,
                    createdAt: DateTime.now(),
                    updatedAt: DateTime.now(),
                  );

                  // Отправляем событие создания в BLoC
                  context.read<CalendarBloc>().add(CreateEvent(event));

                  // Закрываем диалог
                  Navigator.pop(dialogContext);
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }
}
