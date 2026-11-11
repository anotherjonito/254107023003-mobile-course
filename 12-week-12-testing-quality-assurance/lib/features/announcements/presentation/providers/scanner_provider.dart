import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/text_scanner.dart';

final textScannerProvider = Provider<TextScanner>(
  (ref) => AssetTextScanner('assets/papan.png'),
);
