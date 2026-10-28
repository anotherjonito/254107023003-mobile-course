import 'dart:io';

import 'package:flutter/services.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

/// Membaca teks dari sebuah gambar. Implementasi ML Kit dipakai di aplikasi;
/// test menggantinya dengan pembaca palsu.
abstract class TextScanner {
  Future<String> recognize();
}

class AssetTextScanner implements TextScanner {
  AssetTextScanner(this.assetPath);
  final String assetPath;

  @override
  Future<String> recognize() async {
    final data = await rootBundle.load(assetPath);
    final file = File(
      '${Directory.systemTemp.path}${Platform.pathSeparator}papan-scan.png',
    );
    await file.writeAsBytes(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      flush: true,
    );
    final recognizer = TextRecognizer();
    try {
      final result = await recognizer.processImage(
        InputImage.fromFilePath(file.path),
      );
      return result.text;
    } finally {
      await recognizer.close();
    }
  }
}
