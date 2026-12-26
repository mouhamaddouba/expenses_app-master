import 'dart:async';

import 'package:http/http.dart' as http;

import 'mock_engine.dart';

/// An http client that answers from the built-in [MockEngine] instead of the
/// network, with a short, human delay so loading states can be seen.
class MockBackendClient extends http.BaseClient {
  MockBackendClient(this.engine, {this.latency = const Duration(milliseconds: 520)});

  final MockEngine engine;
  final Duration latency;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final body = await request.finalize().toBytes();
    final headers = {for (final e in request.headers.entries) e.key.toLowerCase(): e.value};
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    final res = engine.handle(MockRequest(
      method: request.method,
      path: request.url.path,
      query: request.url.queryParameters,
      headers: headers,
      body: body,
    ));
    return http.StreamedResponse(
      Stream.value(res.body),
      res.status,
      headers: {'content-type': res.contentType},
      request: request,
    );
  }
}
