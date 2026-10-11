// Server tiruan untuk menguji state empty / error 500 / timeout di emulator.
//
//   dart run tool/mock_server.dart empty   -> GET /posts = []
//   dart run tool/mock_server.dart error   -> semua request = HTTP 500
//   dart run tool/mock_server.dart slow    -> balasan setelah 15 detik
//
// Jalankan aplikasi dengan:
//   flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080
// (10.0.2.2 adalah alamat komputer host dari dalam emulator Android.)
import 'dart:convert';
import 'dart:io';

Future<void> main(List<String> args) async {
  final mode = args.isEmpty ? 'empty' : args.first;
  // Cukup loopback: emulator meneruskan 10.0.2.2 ke 127.0.0.1 milik host.
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 8080);
  stdout.writeln('mock_server mode=$mode di http://localhost:8080');

  // listen (bukan await for) agar request lambat tidak menahan request lain.
  server.listen((request) => _handle(request, mode));
}

Future<void> _handle(HttpRequest request, String mode) async {
  stdout.writeln('${request.method} ${request.uri}');
  final response = request.response..headers.contentType = ContentType.json;
  switch (mode) {
    case 'error':
      response
        ..statusCode = HttpStatus.internalServerError
        ..write(jsonEncode({'message': 'simulasi server error'}));
    case 'slow':
      await Future<void>.delayed(const Duration(seconds: 15));
      response.write('[]');
    default:
      response.write(request.uri.path == '/posts' ? '[]' : '{}');
  }
  await response.close();
}
