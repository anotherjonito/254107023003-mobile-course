import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/providers.dart';
import '../../data/device_repository_impl.dart';
import '../../data/push_service.dart';
import '../../domain/repositories/device_repository.dart';

final deviceRepositoryProvider = Provider<DeviceRepository>(
  (ref) => DeviceRepositoryImpl(ref.watch(dioProvider)),
);

/// Diisi di `main()` karena PushService butuh callback ke router.
final pushServiceProvider = Provider<PushService>(
  (ref) => throw UnimplementedError('pushServiceProvider harus di-override'),
);
