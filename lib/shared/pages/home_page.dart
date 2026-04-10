import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import '../../core/utils/home_widget_service.dart';
import '../../features/calendar/domain/entities/event.dart';
import '../../features/calendar/presentation/bloc/calendar_bloc.dart';
import '../../features/calendar/presentation/bloc/calendar_event.dart';
import '../../features/calendar/presentation/bloc/calendar_state.dart';
import '../../features/tasks/domain/entities/task.dart';
import '../../features/tasks/presentation/bloc/task_bloc.dart';
import '../../features/tasks/presentation/bloc/task_event.dart';
import '../../features/tasks/presentation/bloc/task_state.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    context.read<CalendarBloc>().add(const LoadEvents());
    context.read<TaskBloc>().add(const LoadTasks());
  }

  void _updateWidget(List<Event> events, List<Task> tasks) {
    final dateFormat = DateFormat('MMM dd, yyyy');
    final eventsData = events
        .map(
          (e) => {
            'id': e.id,
            'title': e.title,
            'date': dateFormat.format(e.date),
          },
        )
        .toList();

    final tasksData = tasks
        .map(
          (t) => {'id': t.id, 'title': t.title, 'isCompleted': t.isCompleted},
        )
        .toList();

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
    return MultiBlocListener(
      listeners: [
        BlocListener<CalendarBloc, CalendarState>(
          listenWhen: (previous, current) {
            return previous is! CalendarLoaded || current is CalendarLoaded;
          },
          listener: (context, state) {
            if (state is CalendarLoaded) {
              final taskState = context.read<TaskBloc>().state;
              if (taskState is TaskLoaded) {
                _updateWidget(state.events, taskState.tasks);
              }
            }
          },
        ),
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
        body: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: _CalendarWidget(
                  focusedDay: _focusedDay,
                  selectedDay: _selectedDay,
                  onDaySelected: (selectedDay, focusedDay) {
                    setState(() {
                      _selectedDay = selectedDay;
                      _focusedDay = focusedDay;
                    });
                    context.read<CalendarBloc>().add(
                      LoadEventsByDate(selectedDay),
                    );
                    context.read<TaskBloc>().add(LoadTasksByDate(selectedDay));
                  },
                  onPageChanged: (focusedDay) {
                    setState(() {
                      _focusedDay = focusedDay;
                    });
                  },
                ),
              ),
              const VerticalDivider(width: 1),
              Expanded(child: _TodoListWidget(selectedDay: _selectedDay)),
            ],
          ),
        ),
      ),
    );
  }
}

class _CalendarWidget extends StatelessWidget {
  final DateTime focusedDay;
  final DateTime? selectedDay;
  final void Function(DateTime, DateTime) onDaySelected;
  final void Function(DateTime) onPageChanged;

  const _CalendarWidget({
    required this.focusedDay,
    required this.selectedDay,
    required this.onDaySelected,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CalendarBloc, CalendarState>(
      builder: (context, state) {
        List<Event> events = [];
        if (state is CalendarLoaded) {
          events = state.events;
        }

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                'Calendar',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            TableCalendar<Event>(
              firstDay: DateTime.utc(2020, 1, 1),
              lastDay: DateTime.utc(2030, 12, 31),
              focusedDay: focusedDay,
              selectedDayPredicate: (day) => isSameDay(selectedDay, day),
              calendarFormat: CalendarFormat.week,
              eventLoader: (day) {
                return events.where((event) {
                  return isSameDay(event.date, day);
                }).toList();
              },
              onDaySelected: onDaySelected,
              onPageChanged: onPageChanged,
              headerStyle: const HeaderStyle(
                formatButtonVisible: false,
                titleCentered: true,
              ),
              calendarStyle: CalendarStyle(
                todayDecoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: 0.5),
                  shape: BoxShape.circle,
                ),
                selectedDecoration: const BoxDecoration(
                  color: Colors.deepPurple,
                  shape: BoxShape.circle,
                ),
                markerDecoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            const Divider(),
            Expanded(child: _buildEventsList(state)),
          ],
        );
      },
    );
  }

  Widget _buildEventsList(CalendarState state) {
    if (state is CalendarLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state is CalendarLoaded) {
      if (state.events.isEmpty) {
        return const Center(child: Text('No events'));
      }

      return ListView.builder(
        itemCount: state.events.length,
        itemBuilder: (context, index) {
          final event = state.events[index];
          return ListTile(
            dense: true,
            leading: const Icon(Icons.event, size: 20),
            title: Text(event.title, overflow: TextOverflow.ellipsis),
          );
        },
      );
    }

    return const SizedBox.shrink();
  }
}

class _TodoListWidget extends StatelessWidget {
  final DateTime? selectedDay;

  const _TodoListWidget({required this.selectedDay});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TaskBloc, TaskState>(
      builder: (context, state) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                'Tasks',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            Expanded(child: _buildTasksList(context, state)),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: FilledButton.icon(
                onPressed: () => _showAddTaskDialog(context),
                icon: const Icon(Icons.add),
                label: const Text('Add Task'),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTasksList(BuildContext context, TaskState state) {
    if (state is TaskLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state is TaskError) {
      return Center(child: Text(state.message));
    }

    if (state is TaskLoaded) {
      if (state.tasks.isEmpty) {
        return const Center(child: Text('No tasks'));
      }

      return ListView.builder(
        itemCount: state.tasks.length,
        itemBuilder: (context, index) {
          final task = state.tasks[index];
          return CheckboxListTile(
            value: task.isCompleted,
            onChanged: (value) {
              context.read<TaskBloc>().add(ToggleTaskCompletion(task.id));
            },
            title: Text(
              task.title,
              style: TextStyle(
                decoration: task.isCompleted
                    ? TextDecoration.lineThrough
                    : TextDecoration.none,
              ),
            ),
            controlAffinity: ListTileControlAffinity.leading,
            dense: true,
          );
        },
      );
    }

    return const SizedBox.shrink();
  }

  void _showAddTaskDialog(BuildContext context) {
    final titleController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Add Task'),
          content: TextField(
            controller: titleController,
            decoration: const InputDecoration(
              labelText: 'Task title',
              border: OutlineInputBorder(),
            ),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (titleController.text.isNotEmpty) {
                  final task = Task(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    title: titleController.text,
                    isCompleted: false,
                    dueDate: selectedDay,
                    isSynced: false,
                    createdAt: DateTime.now(),
                    updatedAt: DateTime.now(),
                  );
                  context.read<TaskBloc>().add(CreateTask(task));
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
