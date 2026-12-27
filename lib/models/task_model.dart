import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../theme/app_theme.dart';

enum TaskPriority { high, medium, low }

extension TaskPriorityX on TaskPriority {
  String get label => switch (this) {
    TaskPriority.high => "Tinggi",
    TaskPriority.medium => "Sedang",
    TaskPriority.low => "Rendah",
  };

  Color get color => switch (this) {
    TaskPriority.high => TuntaskColors.high,
    TaskPriority.medium => TuntaskColors.medium,
    TaskPriority.low => TuntaskColors.low,
  };

  Color get softColor => switch (this) {
    TaskPriority.high => TuntaskColors.highSoft,
    TaskPriority.medium => TuntaskColors.mediumSoft,
    TaskPriority.low => TuntaskColors.lowSoft,
  };

  int get rank => switch (this) {
    TaskPriority.high => 0,
    TaskPriority.medium => 1,
    TaskPriority.low => 2,
  };
}

enum TaskCategory { belajar, tugas, pribadi, proyek }

extension TaskCategoryX on TaskCategory {
  String get label => switch (this) {
    TaskCategory.belajar => "Belajar",
    TaskCategory.tugas => "Tugas",
    TaskCategory.pribadi => "Pribadi",
    TaskCategory.proyek => "Proyek",
  };

  IconData get icon => switch (this) {
    TaskCategory.belajar => Icons.menu_book_rounded,
    TaskCategory.tugas => Icons.assignment_ind_rounded,
    TaskCategory.pribadi => Icons.person_outline_outlined,
    TaskCategory.proyek => Icons.code_rounded,
  };
}

class TaskItem {
  final String id;
  final String title;
  final String description;
  final DateTime dueDate;
  final TaskPriority priority;
  final TaskCategory category;
  final bool isDone;

  const TaskItem({
    required this.id,
    required this.title,
    this.description = '',
    required this.dueDate,
    this.priority = TaskPriority.medium,
    this.category = TaskCategory.tugas,
    this.isDone = false,
  });

  bool get isOverdue =>
      !isDone && dateOnly(dueDate).isBefore(dateOnly(DateTime.now()));

  TaskItem copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? dueDate,
    TaskPriority? priority,
    TaskCategory? category,
    bool? isDone,
  }) {
    return TaskItem(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      priority: priority ?? this.priority,
      category: category ?? this.category,
      isDone: isDone ?? this.isDone,
    );
  }
}

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

const List<String> _shortDays = [
  'Sen',
  'Sel',
  'Rab',
  'Kam',
  'Jum',
  'Sab',
  'Min',
];

const List<String> _fullDays = [
  'Senin',
  'Selasa',
  'Rabu',
  'Kamis',
  'Jumat',
  'Sabtu',
  'Minggu',
];

const List<String> _shortMonths = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

String getShortsDayName(DateTime d) => _shortDays[d.weekday - 1];

String formatFullDate(DateTime d) =>
    '${_fullDays[d.weekday - 1]}, ${d.day} ${_shortMonths[d.month - 1]}';

String formatShortDate(DateTime d) {
  final target = dateOnly(d);
  final today = dateOnly(DateTime.now());
  final diff = target.difference(today).inDays;

  if (diff == 0) return 'Hari Ini';
  if (diff == 1) return 'Besok';
  if (diff == -1) return 'Kemarin';
  return '${d.day} ${_shortMonths[d.month - 1]}';
}

List<TaskItem> sampleTaks() {
  final today = dateOnly(DateTime.now());
  return [
    TaskItem(
      id: 't1',
      title: 'Selesaikan slicing UI Beranda',
      description: 'Pastikan jarak card dan warna dark mode konsisten.',
      dueDate: today,
      priority: TaskPriority.high,
      category: TaskCategory.proyek,
    ),
    TaskItem(
      id: 't2',
      title: 'Review materi widget & layout',
      description: 'Fokus di Expanded, Flexible, dan CustomScrollView.',
      dueDate: today,
      priority: TaskPriority.medium,
      category: TaskCategory.belajar,
      isDone: true,
    ),
    TaskItem(
      id: 't3',
      title: 'Kerjakan latihan ERD & relasi tabel',
      description: 'Kumpulkan diagram versi final dalam format PDF.',
      dueDate: today.subtract(const Duration(days: 1)),
      priority: TaskPriority.high,
      category: TaskCategory.tugas,
    ),
    TaskItem(
      id: 't4',
      title: 'Rapikan struktur folder Flutter',
      description: 'Pisahkan folder models, screens, widgets, dan theme.',
      dueDate: today.add(const Duration(days: 1)),
      priority: TaskPriority.low,
      category: TaskCategory.proyek,
    ),
    TaskItem(
      id: 't5',
      title: 'Catatan ringkasan materi harian',
      description: 'Tulis poin penting untuk bahan review akhir pekan.',
      dueDate: today.add(const Duration(days: 2)),
      priority: TaskPriority.medium,
      category: TaskCategory.tugas,
    ),
    TaskItem(
      id: 't6',
      title: 'Olahraga ringan 30 menit',
      description: 'Stretching dan jalan sore.',
      dueDate: today,
      priority: TaskPriority.low,
      category: TaskCategory.pribadi,
      isDone: true,
    ),
  ];
}
