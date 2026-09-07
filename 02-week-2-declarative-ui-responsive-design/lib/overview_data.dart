import 'package:flutter/material.dart';

class StudentProfile {
  const StudentProfile({
    required this.name,
    required this.nim,
    required this.className,
    required this.course,
  });

  final String name;
  final String nim;
  final String className;
  final String course;

  String get initials => name
      .split(' ')
      .where((part) => part.isNotEmpty)
      .take(2)
      .map((part) => part[0].toUpperCase())
      .join();
}

class OverviewItem {
  const OverviewItem({
    required this.title,
    required this.value,
    required this.icon,
    required this.caption,
  });

  final String title;
  final String value;
  final IconData icon;
  final String caption;
}

const studentProfile = StudentProfile(
  name: 'Joni Yoga Kusuma',
  nim: '254107023003',
  className: 'TI-3F',
  course: 'Pemrograman Mobile',
);

const overviewItems = [
  OverviewItem(
    title: 'Tugas aktif',
    value: '8',
    icon: Icons.assignment_outlined,
    caption: '2 tenggat minggu ini',
  ),
  OverviewItem(
    title: 'Kehadiran',
    value: '92%',
    icon: Icons.how_to_reg_outlined,
    caption: 'Batas minimal 80%',
  ),
  OverviewItem(
    title: 'Portfolio',
    value: 'Siap',
    icon: Icons.folder_open_outlined,
    caption: 'Folder minggu 1–2 lengkap',
  ),
  OverviewItem(
    title: 'Minggu kuliah',
    value: '02',
    icon: Icons.calendar_month_outlined,
    caption: 'Declarative UI & Responsive',
  ),
  OverviewItem(
    title: 'Codelab selesai',
    value: '2/16',
    icon: Icons.task_alt,
    caption: 'Minggu 1 dan 2',
  ),
  OverviewItem(
    title: 'Materi berikutnya',
    value: 'M03',
    icon: Icons.navigation_outlined,
    caption: 'Navigation & State Management',
  ),
];
