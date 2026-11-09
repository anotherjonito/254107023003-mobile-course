import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/format.dart';
import '../../../../shared/providers.dart';
import '../../../announcements/presentation/providers/announcement_providers.dart';
import '../../../auth/domain/entities/session_info.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/push_service.dart';
import '../providers/notification_providers.dart';

/// Halaman debug: bukti token lifecycle tanpa pernah menampilkan token penuh.
class NotificationPage extends ConsumerStatefulWidget {
  const NotificationPage({super.key});

  @override
  ConsumerState<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends ConsumerState<NotificationPage> {
  SessionInfo? _session;

  @override
  void initState() {
    super.initState();
    _readSession();
  }

  Future<void> _readSession() async {
    final session = await ref.read(sessionInspectorProvider).inspect();
    if (!mounted) return;
    setState(() => _session = session);
  }

  Future<void> _expire({required bool refreshToo}) async {
    await ref
        .read(sessionInspectorProvider)
        .expireForDemo(refreshToo: refreshToo);
    ref
        .read(sessionLogProvider.notifier)
        .add(
          refreshToo
              ? 'Access + refresh token dibuat kedaluwarsa (uji)'
              : 'Access token dibuat kedaluwarsa (uji)',
        );
    await _readSession();
  }

  Future<void> _callApi() async {
    final result = await ref.read(getAnnouncementsProvider).call();
    ref
        .read(sessionLogProvider.notifier)
        .add(
          result.failure == null
              ? 'GET /announcements: 200'
              : 'GET /announcements: ${result.failure!.message}',
        );
    ref.invalidate(announcementsProvider);
    await _readSession();
  }

  String _expiry(DateTime? value) =>
      value == null ? '-' : formatExpiry(value, now: DateTime.now());

  @override
  Widget build(BuildContext context) {
    final push = ref.watch(pushServiceProvider);
    final sessionLog = ref.watch(sessionLogProvider);
    final backendLog = campusApiUrl.isEmpty
        ? ref.watch(mockBackendProvider).log
        : const <String>[];
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Notifikasi & sesi')),
      body: ListenableBuilder(
        listenable: push,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: [
            _Section('Sesi (flutter_secure_storage)', textTheme),
            ListTile(
              dense: true,
              title: Text('Access token: ${_session?.accessPreview ?? '-'}'),
              subtitle: Text(
                'Berlaku sampai ${_expiry(_session?.accessExpiry)}',
              ),
            ),
            ListTile(
              dense: true,
              title: Text('Refresh token: ${_session?.refreshPreview ?? '-'}'),
              subtitle: Text(
                'Berlaku sampai ${_expiry(_session?.refreshExpiry)}',
              ),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                OutlinedButton(
                  onPressed: () => _expire(refreshToo: false),
                  child: const Text('Kedaluwarsakan access'),
                ),
                OutlinedButton(
                  onPressed: () => _expire(refreshToo: true),
                  child: const Text('Kedaluwarsakan semua'),
                ),
                FilledButton(
                  onPressed: _callApi,
                  child: const Text('Panggil API'),
                ),
              ],
            ),
            for (final event in sessionLog)
              ListTile(
                dense: true,
                leading: const Icon(Icons.history, size: 18),
                title: Text(event),
              ),
            const Divider(height: 32),
            _Section('Firebase Cloud Messaging', textTheme),
            ListTile(
              dense: true,
              leading: Icon(
                push.fcmReady ? Icons.check_circle : Icons.info_outline,
              ),
              title: Text(push.fcmReady ? 'FCM aktif' : 'FCM tidak aktif'),
              subtitle: push.fcmReady
                  ? Text(
                      'Token: ${push.tokenPreview} · topik '
                      '$topicPengumuman: ${push.subscribed ? 'ya' : 'belum'}',
                    )
                  : Text(push.fcmUnavailableReason ?? '-'),
            ),
            ListTile(
              dense: true,
              leading: const Icon(Icons.notifications_active_outlined),
              title: Text(
                'Izin notifikasi: ${switch (push.permissionGranted) {
                  true => 'diizinkan',
                  false => 'ditolak',
                  null => 'belum diminta',
                }}',
              ),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                FilledButton(
                  onPressed: push.enable,
                  child: const Text('Aktifkan notifikasi'),
                ),
                OutlinedButton(
                  onPressed: push.sendTestNotification,
                  child: const Text('Kirim notifikasi uji (5 dtk)'),
                ),
              ],
            ),
            for (final event in push.events)
              ListTile(
                dense: true,
                leading: const Icon(Icons.bolt, size: 18),
                title: Text(event),
              ),
            if (backendLog.isNotEmpty) ...[
              const Divider(height: 32),
              _Section('Log backend tiruan', textTheme),
              for (final line in backendLog.reversed)
                ListTile(dense: true, title: Text(line)),
            ],
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.textTheme);

  final String title;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
    child: Semantics(
      header: true,
      child: Text(title, style: textTheme.titleSmall),
    ),
  );
}
