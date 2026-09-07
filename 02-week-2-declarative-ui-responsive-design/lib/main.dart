import 'package:flutter/material.dart';

import 'academic_overview_page.dart';

void main() => runApp(const DashboardApp());

ThemeData buildTheme(Brightness brightness) => ThemeData(
  useMaterial3: true,
  colorSchemeSeed: Colors.indigo,
  brightness: brightness,
);

class DashboardApp extends StatefulWidget {
  const DashboardApp({super.key});

  @override
  State<DashboardApp> createState() => _DashboardAppState();
}

class _DashboardAppState extends State<DashboardApp> {
  // Awalnya mengikuti tema sistem, setelah itu dikendalikan oleh switch.
  late bool isDark =
      WidgetsBinding.instance.platformDispatcher.platformBrightness ==
      Brightness.dark;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Academic Overview',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      home: AcademicOverviewPage(
        isDark: isDark,
        onDarkChanged: (value) => setState(() => isDark = value),
      ),
    );
  }
}
