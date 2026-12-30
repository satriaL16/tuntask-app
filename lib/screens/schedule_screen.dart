import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/task_card.dart';

class ScheduleScreen extends StatelessWidget {
  final List<TaskItem> tasks;
  final DateTime selectedDate;
  final ValueChanged<DateTime> onSelectedDate;
  final ValueChanged<String> onToggle;
  final ValueChanged<TaskItem> onEdit;
  final ValueChanged<TaskItem> onDelete;
  final ValueChanged<DateTime> onAddForDate;

  const ScheduleScreen({
    super.key,
    required this.tasks,
    required this.selectedDate,
    required this.onSelectedDate,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
    required this.onAddForDate,
  });

  @override
  Widget build(BuildContext context) {
    final today = dateOnly(DateTime.now());
    final days = List.generate(7, (i) => today.add(Duration(days: i - 1)));

    final normalizedSelected = dateOnly(selectedDate);
    final overdueTasks = tasks.where((t) => t.isOverdue).toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));

    final dayTasks =
        tasks.where((t) => dateOnly(t.dueDate) == normalizedSelected).toList()
          ..sort((a, b) {
            if (a.isDone != b.isDone) return a.isDone ? 1 : -1;
            return a.priority.rank.compareTo(b.priority.rank);
          });

    return SafeArea(
        bottom: false,
        child: CustomScrollView(
            slivers: [],
        ),
    );
  }
}
