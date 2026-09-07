import 'package:flutter/material.dart';

import '../overview_data.dart';

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({required this.profile, super.key});

  final StudentProfile profile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final onContainer = scheme.onPrimaryContainer;

    return Semantics(
      container: true,
      label:
          'Profil mahasiswa ${profile.name}, NIM ${profile.nim}, '
          'kelas ${profile.className}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: scheme.primaryContainer,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 32,
              backgroundColor: scheme.primary,
              foregroundColor: scheme.onPrimary,
              child: Text(
                profile.initials,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: scheme.onPrimary,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    profile.name,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: onContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'NIM ${profile.nim} · ${profile.className}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: onContainer,
                    ),
                  ),
                  Text(
                    profile.course,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: onContainer,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
