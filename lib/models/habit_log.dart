import 'package:isar/isar.dart';

part 'habit_log.g.dart';

@collection
class HabitLog {
  Id id = Isar.autoIncrement;

  @Index(unique: true, composite: [CompositeIndex('dateKey')])
  late int habitId;

  late String dateKey;
  late String status;
}
