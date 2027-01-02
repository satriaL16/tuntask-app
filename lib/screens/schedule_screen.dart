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
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Jadwal',
                    style: TextStyle(
                      color: TuntaskColors.textPrimary,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.6,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Pantau agenda harian dan tugas yang terlewat.',
                    style: TextStyle(
                      color: TuntaskColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 82,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: days.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, i) {
                        final date = days[i];
                        final isSelected = date == normalizedSelected;
                        final hasPending = tasks.any(
                          (t) => !t.isDone && dateOnly(t.dueDate) == date,
                        );
                        return _DateTile(
                          date: date,
                          isSelected: isSelected,
                          isToday: date == today,
                          hasPending: hasPending,
                          onTap: () => onSelectedDate(date),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (overdueTasks.isNotEmpty && normalizedSelected == today)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 8, 10, 8),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.warning_amber_rounded,
                          color: TuntaskColors.high,
                          size: 18,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Terlewat (${overdueTasks.length})',
                          style: const TextStyle(
                            color: TuntaskColors.high,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ...overdueTasks.map(
                      (task) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: TaskCard(
                          task: task,
                          onToggle: () => onToggle(task.id),
                          onTap: () => onEdit(task),
                          onDelete: () => onDelete(task),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                  ],
                ),
              ),
            ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${formatShortDate(normalizedSelected)} • ${formatFullDate(normalizedSelected)}',
                      style: TextStyle(
                        color: TuntaskColors.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => onAddForDate(normalizedSelected),
                    style: TextButton.styleFrom(
                      foregroundColor: TuntaskColors.primaryLight,
                      visualDensity: VisualDensity.compact,
                    ),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Tambah'),
                  ),
                ],
              ),
            ),
          ),
          if (dayTasks.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(
                icon: Icons.event_available_rounded,
                title: 'Tidak ada jadwal',
                subtitle:
                    'Belum ada tugas yang jatuh tempo pada ${formatFullDate(normalizedSelected)}.',
                actionLabel: 'Buat Tugas di Tanggal Ini',
                onAction: () => onAddForDate(normalizedSelected),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
              sliver: SliverList.separated(
                itemCount: dayTasks.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  final task = dayTasks[i];
                  return TaskCard(
                    task: task,
                    onToggle: () => onToggle(task.id),
                    onTap: () => onEdit(task),
                    onDelete: () => onDelete(task),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _DateTile extends StatelessWidget {
  final DateTime date;
  final bool isSelected;
  final bool isToday;
  final bool hasPending;
  final VoidCallback onTap;

  const _DateTile({
    required this.date,
    required this.isSelected,
    required this.isToday,
    required this.hasPending,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 58,
        decoration: BoxDecoration(
          color: isSelected ? TuntaskColors.primary : TuntaskColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? TuntaskColors.primaryLight
                : isToday
                    ? const Color(0x884BB8FA)
                    : TuntaskColors.border,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              getShortsDayName(date),
              style: TextStyle(
                color: isSelected ? Colors.white : TuntaskColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${date.day}',
              style: TextStyle(
                color: isSelected ? Colors.white: TuntaskColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: hasPending
                    ? (isSelected ? Colors.white : TuntaskColors.primaryLight)
                    : Colors.transparent,
              ),
            )
          ],
        ),
      ),
    );
  }
}
