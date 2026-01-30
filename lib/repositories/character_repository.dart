import 'package:isar/isar.dart';
import '../models/character.dart';

class CharacterRepository {
  CharacterRepository(this._isar);

  final Isar _isar;

  Future<Character?> getByHabitId(int habitId) {
    return _isar.characters.filter().habitIdEqualTo(habitId).findFirst();
  }

  Future<Map<int, Character>> getByHabitIds(List<int> habitIds) async {
    if (habitIds.isEmpty) {
      return {};
    }
    final items = await _isar.characters
        .filter()
        .anyOf(habitIds, (q, id) => q.habitIdEqualTo(id))
        .findAll();
    return {for (final item in items) item.habitId: item};
  }

  Future<List<Character>> getAll() {
    return _isar.characters.where().findAll();
  }

  Future<void> createForHabit(int habitId) async {
    final character = Character()
      ..habitId = habitId
      ..stage = 0
      ..xp = 0
      ..mood = 0;
    await _isar.writeTxn(() => _isar.characters.put(character));
  }
}
