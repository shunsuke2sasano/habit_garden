import 'package:isar/isar.dart';
import '../models/habit_log.dart';

class LogRepository {
  LogRepository(this._isar);

  final Isar _isar;

  Future<List<HabitLog>> getLogsForDate(String dateKey) {
    return _isar.habitLogs.filter().dateKeyEqualTo(dateKey).findAll();
  }

  Future<HabitLog?> getForHabitDate(int habitId, String dateKey) {
    return _isar.habitLogs.filter().habitIdEqualTo(habitId).dateKeyEqualTo(dateKey).findFirst();
  }

  Future<int> getCountForHabit(int habitId) {
    return _isar.habitLogs.filter().habitIdEqualTo(habitId).count();
  }

  Future<List<HabitLog>> getAll() {
    return _isar.habitLogs.where().findAll();
  }
}
