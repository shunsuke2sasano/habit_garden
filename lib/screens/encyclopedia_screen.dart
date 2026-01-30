import 'package:flutter/material.dart';
import '../db/isar_service.dart';
import '../models/character.dart';
import '../utils/stage_rules.dart';
import '../widgets/character_tile.dart';

class EncyclopediaScreen extends StatefulWidget {
  const EncyclopediaScreen({super.key});

  @override
  State<EncyclopediaScreen> createState() => _EncyclopediaScreenState();
}

class _EncyclopediaScreenState extends State<EncyclopediaScreen> {
  final _service = IsarService.instance;

  List<Character> _characters = [];
  Map<int, String> _habitNames = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final characters = await _service.characterRepository.getAll();
    final habits = await _service.habitRepository.getAll();
    final habitNames = {for (final habit in habits) habit.id: habit.name};

    if (!mounted) return;
    setState(() {
      _characters = characters;
      _habitNames = habitNames;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Encyclopedia'),
        backgroundColor: const Color(0xFFF4F5F2),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    '解除条件',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    StageRules.ruleText(),
                    style: TextStyle(color: Colors.grey.shade700),
                  ),
                  const SizedBox(height: 16),
                  ..._characters.map(
                    (character) => CharacterTile(
                      title: _habitNames[character.habitId] ?? 'Habit ${character.habitId}',
                      character: character,
                    ),
                  ),
                  if (_characters.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 48),
                      child: Center(
                        child: Text(
                          'キャラクターがまだいません。',
                          style: TextStyle(color: Colors.grey.shade700),
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}
