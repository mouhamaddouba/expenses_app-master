// ignore_for_file: avoid_relative_lib_imports
import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

import '../../lib/data/mock/mock_engine.dart';
import '../bin/server.dart' as server;

void main() {
  late HttpServer http;
  late String base;
  final client = HttpClient();

  setUpAll(() async {
    http = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    base = 'http://127.0.0.1:${http.port}';
    final engine = MockEngine(publicBase: base);
    http.listen((r) => server.handle(engine, r));
  });

  tearDownAll(() async {
    client.close(force: true);
    await http.close(force: true);
  });

  Future<(int, String)> call(String method, String path,
      {String? token, List<int>? body, String? contentType}) async {
    final req = await client.openUrl(method, Uri.parse('$base$path'));
    if (token != null) req.headers.set('Authorization', 'Bearer $token');
    if (contentType != null) req.headers.set('Content-Type', contentType);
    if (body != null) req.add(body);
    final res = await req.close();
    return (res.statusCode, await res.transform(utf8.decoder).join());
  }

  Future<String> login() async {
    final (status, text) = await call('POST', '/auth/login',
        body: utf8.encode('email=demo%40baitoko.app&password=12345678'),
        contentType: 'application/x-www-form-urlencoded');
    expect(status, 200);
    return jsonDecode(text)['access_token'] as String;
  }

  test('wrong password is 401', () async {
    final (status, _) = await call('POST', '/auth/login',
        body: utf8.encode('email=demo%40baitoko.app&password=nope'),
        contentType: 'application/x-www-form-urlencoded');
    expect(status, 401);
  });

  test('login returns the original user shape', () async {
    final (_, text) = await call('POST', '/auth/login',
        body: utf8.encode('email=demo%40baitoko.app&password=12345678'),
        contentType: 'application/x-www-form-urlencoded');
    final json = jsonDecode(text);
    expect(json['user']['nameDetails']['nameKanji'], 'Hana');
    expect(json['user']['_id'], isNotEmpty);
  });

  test('receipts list needs a token', () async {
    final (status, _) = await call('GET', '/api/get_employee_receipts_list?month=11');
    expect(status, 401);
  });

  test('receipts list matches the original JSON', () async {
    final token = await login();
    final (status, text) = await call('GET',
        '${MockEngine.apiPrefix}/api/get_employee_receipts_list?userId=u_hana&month=11',
        token: token);
    expect(status, 200);
    final json = jsonDecode(text) as Map<String, dynamic>;
    for (final key in ['status', 'total', 'totalAccepted', 'balance', 'lastReceiptDate', 'employee', 'asStatus', 'results']) {
      expect(json.containsKey(key), isTrue, reason: key);
    }
    final results = json['results'] as List;
    expect(results, isNotEmpty);
    final first = results.first as Map<String, dynamic>;
    expect(first.keys, containsAll(['_id', 'amount', 'date', 'status', 'img', 'userId']));
    final (imgStatus, svg) = await call('GET', Uri.parse(first['img'] as String).path);
    expect(imgStatus, 200);
    expect(svg, contains('<svg'));
  });

  test('add then delete a receipt', () async {
    final token = await login();
    const boundary = 'xyzBOUNDARY';
    final body = <int>[
      ...utf8.encode('--$boundary\r\nContent-Disposition: form-data; name="amount"\r\n\r\n1200\r\n'),
      ...utf8.encode('--$boundary\r\nContent-Disposition: form-data; name="shopName"\r\n\r\nTest Shop\r\n'),
      ...utf8.encode('--$boundary\r\nContent-Disposition: form-data; name="img"; filename="r.jpg"\r\nContent-Type: image/jpeg\r\n\r\n'),
      ...List<int>.generate(64, (i) => i),
      ...utf8.encode('\r\n--$boundary--\r\n'),
    ];
    final (status, text) = await call('POST', '/api/add_receipt',
        token: token, body: body, contentType: 'multipart/form-data; boundary=$boundary');
    expect(status, 200);
    final receipt = jsonDecode(text)['receipt'];
    expect(receipt['amount'], 1200);
    expect(receipt['status'], 'prossing');
    final (imgStatus, _) = await call('GET', Uri.parse(receipt['img'] as String).path);
    expect(imgStatus, 200);
    final (delStatus, _) = await call('GET', '/api/delete_receipt?receiptId=${receipt['_id']}', token: token);
    expect(delStatus, 200);
    final (again, _) = await call('GET', '/api/delete_receipt?receiptId=${receipt['_id']}', token: token);
    expect(again, 404);
  });

  test('future months are empty', () async {
    final token = await login();
    final next = DateTime.now().year + 1;
    final (_, text) = await call('GET', '/api/get_employee_receipts_list?month=1&year=$next', token: token);
    expect(jsonDecode(text)['results'], isEmpty);
  });
}
