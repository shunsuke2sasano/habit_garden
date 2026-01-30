import 'package:flutter/material.dart';
import '../db/isar_service.dart';
import '../models/habit.dart';
import 'habit_detail_screen.dart';

class HabitListScreen extends StatefulWidget {
  const HabitListScreen({super.key});

  @override
  State<HabitListScreen> createState() => _HabitListScreenState();
}

class _HabitListScreenState extends State<HabitListScreen> {
  final _service = IsarService.instance;

  List<Habit> _habits = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final habits = await _service.habitRepository.getAll();
    if (!mounted) return;
    setState(() {
      _habits = habits;
      _loading = false;
    });
  }

  Future<void> _createHabit() async {
    final controller = TextEditingController();
    HabitDifficulty selectedDifficulty = HabitDifficulty.normal;

    final result = await showDialog<({String name, HabitDifficulty difficulty})>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('新しい習慣'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: controller,
                    decoration: const InputDecoration(hintText: '名前を入力'),
                    autofocus: true,
                  ),
                  const SizedBox(height: 16),
                  const Text('難易度'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('かんたん'),
                        selected: selectedDifficulty == HabitDifficulty.easy,
                        onSelected: (_) => setState(() {
                          selectedDifficulty = HabitDifficulty.easy;
                        }),
                      ),
                      ChoiceChip(
                        label: const Text('ふつう'),
                        selected: selectedDifficulty == HabitDifficulty.normal,
                        onSelected: (_) => setState(() {
                          selectedDifficulty = HabitDifficulty.normal;
                        }),
                      ),
                      ChoiceChip(
                        label: const Text('むずかしい'),
                        selected: selectedDifficulty == HabitDifficulty.hard,
                        onSelected: (_) => setState(() {
                          selectedDifficulty = HabitDifficulty.hard;
                        }),
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('キャンセル'),
                ),
                FilledButton(
                  onPressed: () {
                    final name = controller.text.trim();
                    if (name.isEmpty) {
                      return;
                    }
                    Navigator.of(context).pop((
                      name: name,
                      difficulty: selectedDifficulty,
                    ));
                  },
                  child: const Text('作成'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result == null || result.name.isEmpty) {
      return;
    }

    final habitId = await _service.habitRepository.create(
      result.name,
      difficulty: result.difficulty,
    );
    await _service.characterRepository.createForHabit(habitId);
    _load();
  }

  Future<void> _toggleHabit(Habit habit) async {
    await _service.habitRepository.toggleActive(habit);
    _load();
  }

  Future<void> _deleteHabit(Habit habit) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('削除しますか？'),
        content: Text('「${habit.name}」を削除します。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('キャンセル'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('削除'),
          ),
        ],
      ),
    );

    if (confirmed != true) {
      return;
    }

    await _service.deleteHabitCompletely(habit.id);
    _load();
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Habits'),
        backgroundColor: const Color(0xFFF4F5F2),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _createHabit,
        backgroundColor: const Color(0xFF7BAE7F),
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemBuilder: (context, index) {
                  final habit = _habits[index];
                  return ListTile(
                    onTap: () => _openDetail(habit),
                    title: Text(habit.name),
                    subtitle: Text(habit.isActive ? 'アクティブ' : '非アクティブ'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Switch(
                          value: habit.isActive,
                          onChanged: (_) => _toggleHabit(habit),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => _deleteHabit(habit),
                        ),
                      ],
                    ),
                  );
                },
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemCount: _habits.length,
              ),
            ),
    );
  }
}
