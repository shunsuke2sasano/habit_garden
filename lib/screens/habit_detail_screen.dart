import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../db/isar_service.dart';
import '../models/habit.dart';
import '../models/character.dart';
import '../models/inventory.dart';
import '../utils/date_key.dart';
import '../utils/stage_rules.dart';

class HabitDetailScreen extends StatefulWidget {
  const HabitDetailScreen({super.key, required this.habitId});

  final int habitId;

  @override
  State<HabitDetailScreen> createState() => _HabitDetailScreenState();
}

class _HabitDetailScreenState extends State<HabitDetailScreen> {
  final _service = IsarService.instance;
  final _dateFormat = DateFormat('yyyy-MM-dd');

  Habit? _habit;
  Character? _character;
  Inventory? _inventory;
  int _totalCount = 0;
  bool _doneToday = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final habit = await _service.habitRepository.getById(widget.habitId);
    final character = await _service.characterRepository.getByHabitId(widget.habitId);
    final totalCount = await _service.logRepository.getCountForHabit(widget.habitId);
    final todayLog = await _service.logRepository.getForHabitDate(widget.habitId, DateKey.today());
    final inventory = await _service.inventoryRepository.getOrCreate();

    if (!mounted) return;
    setState(() {
      _habit = habit;
      _character = character;
      _totalCount = totalCount;
      _doneToday = todayLog != null;
      _inventory = inventory;
      _loading = false;
    });
  }

  Future<void> _markDone() async {
    final success = await _service.markTodayDone(
      habitId: widget.habitId,
      dateKey: DateKey.today(),
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(success ? '今日達成！' : 'すでに達成済みです')),
    );
    _load();
  }

  Future<void> _undo() async {
    final success = await _service.undoToday(
      habitId: widget.habitId,
      dateKey: DateKey.today(),
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(success ? '取り消しました' : '取り消せる記録がありません')),
    );
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Habit Detail'),
        backgroundColor: const Color(0xFFF4F5F2),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _habit == null
              ? const Center(child: Text('習慣が見つかりません'))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text(
                      _habit!.name,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text('作成日: ${_dateFormat.format(_habit!.createdAt)}'),
                    const SizedBox(height: 16),
                    _buildStatRow('今日の達成', _doneToday ? '達成済み' : '未達成'),
                    _buildStatRow('累計達成回数', '$_totalCount'),
                    _buildStatRow('現在ステージ', StageRules.label(_character?.stage ?? 0)),
                    _buildStatRow('XP', '${_character?.xp ?? 0}'),
                    _buildStatRow('エサ数（全体）', '${_inventory?.foodCount ?? 0}'),
                    const SizedBox(height: 24),
                    if (!_doneToday)
                      FilledButton.icon(
                        onPressed: _markDone,
                        icon: const Icon(Icons.check),
                        label: const Text('今日達成'),
                      )
                    else
                      OutlinedButton.icon(
                        onPressed: _undo,
                        icon: const Icon(Icons.undo),
                        label: const Text('取り消し'),
                      ),
                    const SizedBox(height: 12),
                    Text(
                      StageRules.ruleText(),
                      style: TextStyle(color: Colors.grey.shade700),
                    ),
                  ],
                ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
