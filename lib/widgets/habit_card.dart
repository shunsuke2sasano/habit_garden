import 'package:flutter/material.dart';
import '../models/habit.dart';
import '../models/character.dart';
import '../utils/stage_rules.dart';

class HabitCard extends StatelessWidget {
  const HabitCard({
    super.key,
    required this.habit,
    required this.character,
    required this.isDone,
    required this.onTap,
  });

  final Habit habit;
  final Character? character;
  final bool isDone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final stage = character?.stage ?? 0;
    final emoji = StageRules.emoji(stage);
    final label = StageRules.label(stage);

    return Card(
      elevation: 0,
      color: const Color(0xFFFDFCF8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: isDone ? const Color(0xFFE6F2E6) : const Color(0xFFEDEDED),
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: Text(
                  emoji,
                  style: const TextStyle(fontSize: 26),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      habit.name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      label,
                      style: TextStyle(color: Colors.grey.shade700),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: isDone ? const Color(0xFFDCEFE0) : const Color(0xFFEDEDED),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  isDone ? '起きてる' : '寝てる',
                  style: TextStyle(
                    color: isDone ? const Color(0xFF2D6A3F) : Colors.grey.shade700,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
