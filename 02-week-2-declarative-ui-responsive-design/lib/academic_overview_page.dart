import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'breakpoints.dart';
import 'overview_data.dart';
import 'warmup/profile_card.dart';
import 'widgets/info_grid.dart';
import 'widgets/profile_header.dart';

class AcademicOverviewPage extends StatelessWidget {
  const AcademicOverviewPage({
    required this.isDark,
    required this.onDarkChanged,
    super.key,
  });

  final bool isDark;
  final ValueChanged<bool> onDarkChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Academic Overview'),
        actions: [
          IconButton(
            tooltip: 'Buka kartu profil (warm-up)',
            icon: const Icon(Icons.badge_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const ProfileCardPage()),
            ),
          ),
          ThemeToggle(isDark: isDark, onChanged: onDarkChanged),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= kWideBreakpoint ? 2 : 1;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: kMaxContentWidth),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const ProfileHeader(profile: studentProfile),
                      const SizedBox(height: 24),
                      Semantics(
                        header: true,
                        child: Text(
                          'Ringkasan semester',
                          style: textTheme.titleMedium,
                        ),
                      ),
                      const SizedBox(height: 12),
                      InfoGrid(columns: columns, items: overviewItems),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class ThemeToggle extends StatelessWidget {
  const ThemeToggle({required this.isDark, required this.onChanged, super.key});

  final bool isDark;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: Icon(isDark ? Icons.dark_mode : Icons.light_mode),
        ),
        const SizedBox(width: 4),
        Semantics(
          label: 'Mode gelap',
          child: CupertinoSwitch(value: isDark, onChanged: onChanged),
        ),
        const SizedBox(width: 12),
      ],
    );
  }
}
