// ignore_for_file: avoid_relative_lib_imports
// Standalone demo server for the expenses app.
//
//   cd backend && dart run bin/server.dart            # port 8080
//   PORT=3001 PUBLIC_URL=http://192.168.1.5:3001 dart run bin/server.dart
//
// It answers the same routes and JSON as the original Baitoko servers (auth on
// /auth/login and the expenses API under /test_v0.1/expenses/web/index.php/api
// or plain /api), using the same engine the app uses for its built-in demo.
// Run the app against it with:
//   flutter run --dart-define=USE_MOCK_API=false --dart-define=SERVER_URL=http://<this-machine>:8080
import 'dart:io';

import '../../lib/data/mock/mock_engine.dart';

Future<void> main(List<String> args) async {
  final port = int.tryParse(Platform.environment['PORT'] ?? '') ?? 8080;
  final publicUrl = Platform.environment['PUBLIC_URL'] ?? 'http://localhost:$port';
  final engine = MockEngine(publicBase: publicUrl);
  final server = await HttpServer.bind(InternetAddress.anyIPv4, port);
  stdout.writeln('Baitoko demo server on http://0.0.0.0:$port  (images: $publicUrl)');
  stdout.writeln('Demo login: ${MockEngine.demoEmail} / ${MockEngine.demoPassword}');
  await for (final request in server) {
    await handle(engine, request);
  }
}

Future<void> handle(MockEngine engine, HttpRequest request) async {
  final body = await request.fold<List<int>>(<int>[], (all, chunk) => all..addAll(chunk));
  final headers = <String, String>{};
  request.headers.forEach((name, values) => headers[name.toLowerCase()] = values.join(','));
  final response = engine.handle(MockRequest(
    method: request.method,
    path: request.uri.path,
    query: request.uri.queryParameters,
    headers: headers,
    body: body,
  ));
  final out = request.response
    ..statusCode = response.status
    ..headers.set('Access-Control-Allow-Origin', '*')
    ..headers.set('Access-Control-Allow-Headers', 'Authorization, Content-Type')
    ..headers.set('Access-Control-Allow-Methods', 'GET, POST, OPTIONS')
    ..headers.set(HttpHeaders.contentTypeHeader, response.contentType)
    ..add(response.body);
  await out.close();
  stdout.writeln('${request.method} ${request.uri} -> ${response.status}');
}
