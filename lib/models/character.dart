import 'package:isar/isar.dart';

part 'character.g.dart';

@collection
class Character {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late int habitId;

  late int stage;
  late int xp;
  late int mood;
  DateTime? lastInteractedAt;
}
