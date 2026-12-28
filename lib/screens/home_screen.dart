import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/task_card.dart';

enum _HomeFilter { all, active, done, high }

class HomeScreen extends StatefulWidget {
  final List<TaskItem> tasks;
  final ValueChanged<String> onToggle;
  final ValueChanged<TaskItem> onEdit;
  final ValueChanged<TaskItem> onDelete;
  final VoidCallback onAddTap;

  const HomeScreen({
    super.key,
    required this.tasks,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
    required this.onAddTap,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  _HomeFilter _selectedFilter = _HomeFilter.all;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<TaskItem> get _fileteredTasks {
    final normalized = _query.trim().toLowerCase();
    final list = widget.tasks.where((task) {
      final matchesFilter = switch (_selectedFilter) {
        _HomeFilter.all => true,
        _HomeFilter.active => !task.isDone,
        _HomeFilter.done => task.isDone,
        _HomeFilter.high => task.priority == TaskPriority.high && !task.isDone,
      };
      final matchesQuery =
          normalized.isEmpty ||
          task.title.toLowerCase().contains(normalized) ||
          task.description.toLowerCase().contains(normalized) ||
          task.category.label.toLowerCase().contains(normalized);
      return matchesFilter && matchesQuery;
    }).toList();

    list.sort((a, b) {
      if (a.isDone != b.isDone) return a.isDone ? 1 : -1;
      final dateCmp = dateOnly(a.dueDate).compareTo(dateOnly(b.dueDate));
      if (dateCmp != 0) return dateCmp;
      return a.priority.rank.compareTo(b.priority.rank);
    });
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.tasks.length;
    final doneCount = widget.tasks.where((t) => t.isDone).length;
    final activeCount = total - doneCount;
    final ratio = total == 0 ? 0.0 : doneCount / total;
    final filtered = _fileteredTasks;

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
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              formatFullDate(DateTime.now()),
                              style: const TextStyle(
                                color: TuntaskColors.textSecondary,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'Tuntas',
                              style: TextStyle(
                                color: TuntaskColors.textPrimary,
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.6,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: TuntaskColors.primaryLight,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 7),
                            Text(
                              '$activeCount aktif',
                              style: const TextStyle(
                                color: TuntaskColors.textPrimary,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  _ProgressBanner(
                    doneCount: doneCount,
                    totalCount: total,
                    ratio: ratio,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _searchController,
                    onChanged: (value) => setState(() => _query = value),
                    style: const TextStyle(
                      color: TuntaskColors.textPrimary,
                      fontSize: 14,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Cari tugas atau kategori...',
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: TuntaskColors.textMuted,
                        size: 20,
                      ),
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _query = '');
                              },
                              icon: const Icon(
                                Icons.close_rounded,
                                color: TuntaskColors.textMuted,
                                size: 18,
                              ),
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 36,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        _buldChip('Semua', _HomeFilter.all),
                        const SizedBox(width: 8),
                        _buldChip('Aktif', _HomeFilter.active),
                        const SizedBox(width: 8),
                        _buldChip('Selesai', _HomeFilter.done),
                        const SizedBox(width: 8),
                        _buldChip('Prioritas Tinggi', _HomeFilter.high),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
          if (filtered.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(
                icon: total == 0
                    ? Icons.task_alt_rounded
                    : Icons.filter_list_off_rounded,
                title: total == 0
                    ? 'Belum ada tugas'
                    : 'Tidak ada tugas yang cocok',
                subtitle: total == 0
                    ? 'Mulai catat daftar aktivitasmu hari ini agar lebih teratur.'
                    : 'Coba ganti kata kunci pencarian atau reset filter.',
                actionLabel: total == 0 ? 'Tambah Tugas' : 'Reset Filter',
                onAction: () {
                  if (total == 0) {
                    widget.onAddTap();
                  } else {
                    _searchController.clear();
                    setState(() {
                      _query = '';
                      _selectedFilter = _HomeFilter.all;
                    });
                  }
                },
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
              sliver: SliverList.separated(
                itemCount: filtered.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  final task = filtered[i];
                  return TaskCard(
                    task: task,
                    onToggle: () => widget.onToggle(task.id),
                    onTap: () => widget.onEdit(task),
                    onDelete: () => widget.onDelete(task),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buldChip(String label, _HomeFilter filter) {
    final selected = _selectedFilter == filter;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = filter),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? TuntaskColors.primary : TuntaskColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? TuntaskColors.primary : TuntaskColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : TuntaskColors.textSecondary,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _ProgressBanner extends StatelessWidget {
  final int doneCount;
  final int totalCount;
  final double ratio;

  const _ProgressBanner({
    required this.doneCount,
    required this.totalCount,
    required this.ratio,
  });

  @override
  Widget build(BuildContext context) {
    final percent = (ratio * 100).round();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF15284A), Color(0xFF131C31)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x554BB8FA))
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Ringkasan Progres',
                  style: TextStyle(
                    color: TuntaskColors.primaryLight,
                    fontSize: 13,
                    fontWeight: FontWeight.w600
                  ),
                ),
              ),
              Text(
                '$percent%',
                style: const TextStyle(
                  color: TuntaskColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            totalCount == 0
                ? 'Tambahkan tugas pertamamu untuk mulai melacak progres.'
                : '$doneCount dari $totalCount tugas selesai dikerjakan',
            style: const TextStyle(
              color: TuntaskColors.textSecondary,
              fontSize: 13,
            ), 
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadiusGeometry.circular(99),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: ratio),
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) {
                return LinearProgressIndicator(
                  value: value,
                  minHeight: 8,
                  backgroundColor: const Color(0xFF213252),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    TuntaskColors.primaryLight
                  ),
                );
              },
            ),
          )
        ],
      ),
    );
  }
}