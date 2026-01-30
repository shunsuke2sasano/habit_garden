import 'package:flutter/material.dart';
import '../models/character.dart';
import '../utils/stage_rules.dart';

class CharacterTile extends StatelessWidget {
  const CharacterTile({
    super.key,
    required this.title,
    required this.character,
  });

  final String title;
  final Character character;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: const Color(0xFFE6F2E6),
        child: Text(StageRules.emoji(character.stage)),
      ),
      title: Text(title),
      subtitle: Text('${StageRules.label(character.stage)} · XP ${character.xp}'),
    );
  }
}
