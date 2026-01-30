import 'package:flutter/material.dart';
import '../db/isar_service.dart';
import '../models/habit.dart';
import '../models/character.dart';
import '../utils/date_key.dart';
import '../utils/stage_rules.dart';
import '../widgets/habit_card.dart';
import 'habit_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _service = IsarService.instance;

  bool _loading = true;
  List<Habit> _habits = [];
  Map<int, Character> _characters = {};
  Set<int> _doneHabitIds = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final habits = await _service.habitRepository.getActive();
    final ids = habits.map((e) => e.id).toList();
    final characters = await _service.characterRepository.getByHabitIds(ids);
    final logs = await _service.logRepository.getLogsForDate(DateKey.today());
    final doneIds = logs.map((e) => e.habitId).toSet();

    if (!mounted) return;
    setState(() {
      _habits = habits;
      _characters = characters;
      _doneHabitIds = doneIds;
      _loading = false;
    });
  }

  Future<void> _openDetail(Habit habit) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => HabitDetailScreen(habitId: habit.id),
      ),
    );
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final gardenCharacter = _characters.values.isNotEmpty ? _characters.values.first : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        backgroundColor: const Color(0xFFF4F5F2),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                _GardenArea(character: gardenCharacter),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _load,
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: _habits.isEmpty
                          ? [
                              const SizedBox(height: 120),
                              Center(
                                child: Text(
                                  'アクティブな習慣がありません',
                                  style: TextStyle(color: Colors.grey.shade700),
                                ),
                              ),
                            ]
                          : _habits
                              .map(
                                (habit) => Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: HabitCard(
                                    habit: habit,
                                    character: _characters[habit.id],
                                    isDone: _doneHabitIds.contains(habit.id),
                                    onTap: () => _openDetail(habit),
                                  ),
                                ),
                              )
                              .toList(),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _GardenArea extends StatelessWidget {
  const _GardenArea({required this.character});

  final Character? character;

  @override
  Widget build(BuildContext context) {
    final emoji = character != null ? StageRules.emoji(character!.stage) : '🥚';
    final label = character != null ? StageRules.label(character!.stage) : '卵';

    return Container(
      height: 200,
      width: double.infinity,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE6F2E6),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            emoji,
            style: const TextStyle(fontSize: 48),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(color: Colors.grey.shade700),
          ),
        ],
      ),
    );
  }
}
