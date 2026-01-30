import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../models/habit.dart';
import '../models/habit_log.dart';
import '../models/character.dart';
import '../models/inventory.dart';
import '../repositories/habit_repository.dart';
import '../repositories/log_repository.dart';
import '../repositories/character_repository.dart';
import '../repositories/inventory_repository.dart';
import '../utils/stage_rules.dart';

class IsarService {
  IsarService._();

  static final IsarService instance = IsarService._();

  late final Isar isar;
  late final HabitRepository habitRepository;
  late final LogRepository logRepository;
  late final CharacterRepository characterRepository;
  late final InventoryRepository inventoryRepository;

  Future<void> init() async {
    final dir = await getApplicationDocumentsDirectory();
    isar = await Isar.open(
      [HabitSchema, HabitLogSchema, CharacterSchema, InventorySchema],
      directory: dir.path,
    );

    habitRepository = HabitRepository(isar);
    logRepository = LogRepository(isar);
    characterRepository = CharacterRepository(isar);
    inventoryRepository = InventoryRepository(isar);

    await _ensureInventory();
    await _seedIfNeeded();
  }

  Future<void> _ensureInventory() async {
    final existing = await isar.inventorys.get(1);
    if (existing != null) {
      return;
    }
    await isar.writeTxn(() async {
      await isar.inventorys.put(Inventory()
        ..id = 1
        ..foodCount = 0);
    });
  }

  Future<void> _seedIfNeeded() async {
    final count = await isar.habits.count();
    if (count > 0) {
      return;
    }

    await isar.writeTxn(() async {
      final habit1 = Habit()
        ..name = 'ストレッチ'
        ..isActive = true
        ..createdAt = DateTime.now();
      final habit2 = Habit()
        ..name = 'ヨーグルト'
        ..isActive = true
        ..createdAt = DateTime.now();

      final id1 = await isar.habits.put(habit1);
      final id2 = await isar.habits.put(habit2);

      await isar.characters.putAll([
        Character()
          ..habitId = id1
          ..stage = 0
          ..xp = 0
          ..mood = 0,
        Character()
          ..habitId = id2
          ..stage = 0
          ..xp = 0
          ..mood = 0,
      ]);
    });
  }

  Future<bool> markTodayDone({required int habitId, required String dateKey}) async {
    final existing = await logRepository.getForHabitDate(habitId, dateKey);
    if (existing != null) {
      return false;
    }

    await isar.writeTxn(() async {
      await isar.habitLogs.put(HabitLog()
        ..habitId = habitId
        ..dateKey = dateKey
        ..status = 'done');

      final character = await characterRepository.getByHabitId(habitId);
      if (character != null) {
        final nextXp = character.xp + 1;
        character
          ..xp = nextXp
          ..stage = StageRules.fromXp(nextXp)
          ..lastInteractedAt = DateTime.now();
        await isar.characters.put(character);
      }

      var inventory = await isar.inventorys.get(1);
      inventory ??= (Inventory()
        ..id = 1
        ..foodCount = 0);
      inventory.foodCount += 1;
      await isar.inventorys.put(inventory);
    });

    return true;
  }

  Future<bool> undoToday({required int habitId, required String dateKey}) async {
    final existing = await logRepository.getForHabitDate(habitId, dateKey);
    if (existing == null) {
      return false;
    }

    await isar.writeTxn(() async {
      await isar.habitLogs.delete(existing.id);

      final character = await characterRepository.getByHabitId(habitId);
      if (character != null) {
        final nextXp = character.xp > 0 ? character.xp - 1 : 0;
        character
          ..xp = nextXp
          ..stage = StageRules.fromXp(nextXp)
          ..lastInteractedAt = DateTime.now();
        await isar.characters.put(character);
      }

      var inventory = await isar.inventorys.get(1);
      inventory ??= (Inventory()
        ..id = 1
        ..foodCount = 0);
      inventory.foodCount = inventory.foodCount > 0 ? inventory.foodCount - 1 : 0;
      await isar.inventorys.put(inventory);
    });

    return true;
  }

  Future<void> deleteHabitCompletely(int habitId) async {
    await isar.writeTxn(() async {
      await isar.habits.delete(habitId);
      await isar.habitLogs.filter().habitIdEqualTo(habitId).deleteAll();
      final character = await isar.characters.filter().habitIdEqualTo(habitId).findFirst();
      if (character != null) {
        await isar.characters.delete(character.id);
      }
    });
  }
}
