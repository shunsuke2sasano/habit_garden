import 'package:isar/isar.dart';

part 'habit.g.dart';

enum HabitDifficulty {
  easy,
  normal,
  hard,
}

@collection
class Habit {
  Id id = Isar.autoIncrement;
  late String name;
  late bool isActive;
  late DateTime createdAt;
  int difficultyValue = HabitDifficulty.normal.index;

  @ignore
  HabitDifficulty get difficulty {
    if (difficultyValue < 0 || difficultyValue >= HabitDifficulty.values.length) {
      return HabitDifficulty.normal;
    }
    return HabitDifficulty.values[difficultyValue];
  }

  set difficulty(HabitDifficulty value) => difficultyValue = value.index;
}
