import 'package:isar/isar.dart';
import '../models/habit.dart';

class HabitRepository {
  HabitRepository(this._isar);

  final Isar _isar;

  Future<List<Habit>> getAll() async {
    final items = await _isar.habits.where().findAll();
    final fixed = <Habit>[];
    for (final habit in items) {
      if (habit.difficultyValue < 0 ||
          habit.difficultyValue >= HabitDifficulty.values.length) {
        habit.difficultyValue = HabitDifficulty.normal.index;
        fixed.add(habit);
      }
    }
    if (fixed.isNotEmpty) {
      await _isar.writeTxn(() async {
        await _isar.habits.putAll(fixed);
      });
    }
    items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return items;
  }

  Future<List<Habit>> getActive() async {
    final items = await _isar.habits.filter().isActiveEqualTo(true).findAll();
    final fixed = <Habit>[];
    for (final habit in items) {
      if (habit.difficultyValue < 0 ||
          habit.difficultyValue >= HabitDifficulty.values.length) {
        habit.difficultyValue = HabitDifficulty.normal.index;
        fixed.add(habit);
      }
    }
    if (fixed.isNotEmpty) {
      await _isar.writeTxn(() async {
        await _isar.habits.putAll(fixed);
      });
    }
    items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return items;
  }

  Future<int> create(String name, {HabitDifficulty difficulty = HabitDifficulty.normal}) async {
    final habit = Habit()
      ..name = name
      ..isActive = true
      ..createdAt = DateTime.now()
      ..difficulty = difficulty;
    return _isar.writeTxn(() => _isar.habits.put(habit));
  }

  Future<void> toggleActive(Habit habit) async {
    habit.isActive = !habit.isActive;
    await _isar.writeTxn(() => _isar.habits.put(habit));
  }

  Future<void> deleteHabit(int habitId) async {
    await _isar.writeTxn(() => _isar.habits.delete(habitId));
  }

  Future<Habit?> getById(int habitId) => _isar.habits.get(habitId);
}
