import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import '../db/isar_service.dart';
import '../models/habit_log.dart';
import '../utils/date_key.dart';

enum CalendarViewMode { month, twoWeeks }

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  final _service = IsarService.instance;

  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  CalendarViewMode _viewMode = CalendarViewMode.month;
  int _activeCount = 0;
  Map<String, int> _doneCountByKey = {};
  Map<int, String> _habitNames = {};
  List<String> _selectedHabits = [];
  List<HabitLog> _allLogs = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final activeHabits = await _service.habitRepository.getActive();
    final allHabits = await _service.habitRepository.getAll();
    final logs = await _service.logRepository.getAll();

    final doneMap = <String, int>{};
    for (final log in logs) {
      doneMap[log.dateKey] = (doneMap[log.dateKey] ?? 0) + 1;
    }

    final habitNames = {for (final habit in allHabits) habit.id: habit.name};

    if (!mounted) return;
    setState(() {
      _activeCount = activeHabits.length;
      _doneCountByKey = doneMap;
      _habitNames = habitNames;
      _allLogs = logs;
      _selectedDay ??= DateTime.now();
      _selectedHabits = _habitsForDate(DateKey.fromDate(_selectedDay!));
    });
  }

  void _toggleViewMode() {
    setState(() {
      _viewMode = _viewMode == CalendarViewMode.month
          ? CalendarViewMode.twoWeeks
          : CalendarViewMode.month;
      _focusedDay = DateTime.now();
    });
  }

  List<String> _habitsForDate(String dateKey) {
    final items = _allLogs.where((log) => log.dateKey == dateKey).toList();
    return items.map((log) => _habitNames[log.habitId] ?? 'Habit ${log.habitId}').toList();
  }

  @override
  Widget build(BuildContext context) {
    final toggleLabel =
        _viewMode == CalendarViewMode.month ? '2 weeks' : 'Month';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendar'),
        backgroundColor: const Color(0xFFF4F5F2),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '表示切替',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                OutlinedButton(
                  onPressed: _toggleViewMode,
                  child: Text(toggleLabel),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TableCalendar(
              firstDay: DateTime.utc(2020, 1, 1),
              lastDay: DateTime.utc(2035, 12, 31),
              focusedDay: _focusedDay,
              calendarFormat: _viewMode == CalendarViewMode.month
                  ? CalendarFormat.month
                  : CalendarFormat.twoWeeks,
              availableCalendarFormats: const {
                CalendarFormat.month: 'Month',
                CalendarFormat.twoWeeks: '2 weeks',
              },
              headerStyle: const HeaderStyle(formatButtonVisible: false),
              selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
              onDaySelected: (selectedDay, focusedDay) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                  _selectedHabits = _habitsForDate(DateKey.fromDate(selectedDay));
                });
              },
              calendarBuilders: CalendarBuilders(
                defaultBuilder: (context, day, focusedDay) {
                  final key = DateKey.fromDate(day);
                  final done = _doneCountByKey[key] ?? 0;
                  return _buildDayCell(context, day, done);
                },
                todayBuilder: (context, day, focusedDay) {
                  final key = DateKey.fromDate(day);
                  final done = _doneCountByKey[key] ?? 0;
                  return _buildDayCell(context, day, done, isToday: true);
                },
                selectedBuilder: (context, day, focusedDay) {
                  final key = DateKey.fromDate(day);
                  final done = _doneCountByKey[key] ?? 0;
                  return _buildDayCell(context, day, done, isSelected: true);
                },
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '達成状況',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            if (_selectedHabits.isEmpty)
              Text(
                'この日はまだ達成がありません。',
                style: TextStyle(color: Colors.grey.shade700),
              )
            else
              ..._selectedHabits.map(
                (name) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_outline, size: 18, color: Color(0xFF4E7C59)),
                      const SizedBox(width: 8),
                      Text(name),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDayCell(BuildContext context, DateTime day, int done,
      {bool isToday = false, bool isSelected = false}) {
    final baseColor = isSelected
        ? const Color(0xFFDCEFE0)
        : isToday
            ? const Color(0xFFEDEDED)
            : const Color(0xFFFDFCF8);

    return Container(
      margin: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: baseColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('${day.day}'),
          const SizedBox(height: 2),
          Text(
            '$done/$_activeCount',
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey.shade700,
            ),
          ),
        ],
      ),
    );
  }
}
