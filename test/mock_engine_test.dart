import 'dart:convert';

import 'package:expenses_app/data/mock/mock_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  var now = DateTime(2026, 12, 26, 10, 30);
  late MockEngine engine;

  setUp(() {
    now = DateTime(2026, 12, 26, 10, 30);
    engine = MockEngine(publicBase: 'mock://x', clock: () => now, reviewAfter: const Duration(minutes: 1));
  });

  String login() {
    final r = engine.handle(MockRequest(
      method: 'POST',
      path: '/auth/login',
      headers: {'content-type': 'application/x-www-form-urlencoded'},
      body: utf8.encode('email=demo%40baitoko.app&password=12345678'),
    ));
    expect(r.status, 200);
    return jsonDecode(r.text)['access_token'] as String;
  }

  Map<String, dynamic> list(String token, int month) {
    final r = engine.handle(MockRequest(
      method: 'GET',
      path: '${MockEngine.apiPrefix}/api/get_employee_receipts_list',
      query: {'month': '$month', 'year': '2026'},
      headers: {'authorization': 'Bearer $token'},
    ));
    expect(r.status, 200);
    return jsonDecode(r.text) as Map<String, dynamic>;
  }

  test('bad password gets 401 like the original server', () {
    final r = engine.handle(MockRequest(
      method: 'POST',
      path: '/auth/login',
      headers: {'content-type': 'application/x-www-form-urlencoded'},
      body: utf8.encode('email=demo%40baitoko.app&password=wrong!'),
    ));
    expect(r.status, 401);
  });

  test('summary numbers add up', () {
    final json = list(login(), 11);
    final results = (json['results'] as List).cast<Map<String, dynamic>>();
    int sum(String s) => results.where((r) => r['status'] == s).fold(0, (a, r) => a + (r['amount'] as int));
    expect(json['totalAccepted'], sum('accept'));
    expect(json['balance'], sum('prossing'));
    expect(json['total'], sum('accept') + sum('prossing'));
    expect(json['asStatus']['accept'], results.where((r) => r['status'] == 'accept').length);
  });

  test('same month gives the same receipts', () {
    final a = list(login(), 10)['results'];
    final other = MockEngine(publicBase: 'mock://x', clock: () => now);
    engine = other;
    final b = list(login(), 10)['results'];
    expect(jsonEncode(b), jsonEncode(a));
  });

  test('upload, review and delete', () {
    final token = login();
    const boundary = 'b0und';
    final body = [
      ...utf8.encode('--$boundary\r\nContent-Disposition: form-data; name="amount"\r\n\r\n2400\r\n'),
      ...utf8.encode('--$boundary\r\nContent-Disposition: form-data; name="img"; filename="r.svg"\r\nContent-Type: image/svg+xml\r\n\r\n<svg/>\r\n'),
      ...utf8.encode('--$boundary--\r\n'),
    ];
    final added = engine.handle(MockRequest(
      method: 'POST',
      path: '/api/add_receipt',
      headers: {'authorization': 'Bearer $token', 'content-type': 'multipart/form-data; boundary=$boundary'},
      body: body,
    ));
    expect(added.status, 200);
    final receipt = jsonDecode(added.text)['receipt'];
    expect(receipt['status'], 'prossing');
    expect(engine.asset(receipt['img'] as String)!.text, '<svg/>');

    now = now.add(const Duration(minutes: 2));
    final after = list(token, 12)['results'] as List;
    expect(after.firstWhere((r) => r['_id'] == receipt['_id'])['status'], 'accept');

    final del = engine.handle(MockRequest(
      method: 'GET',
      path: '/api/delete_receipt',
      query: {'receiptId': receipt['_id'] as String},
      headers: {'authorization': 'Bearer $token'},
    ));
    expect(del.status, 200);
    expect((list(token, 12)['results'] as List).any((r) => r['_id'] == receipt['_id']), isFalse);
  });
}
