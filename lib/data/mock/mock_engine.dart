// Pure Dart demo backend for the expenses app.
//
// It speaks the same routes and JSON shapes as the original Baitoko servers:
//   POST /auth/login                              (auth server, port 3001)
//   GET  [/test_v0.1/expenses/web/index.php]/api/get_employee_receipts_list
//   GET  [/test_v0.1/expenses/web/index.php]/api/delete_receipt
//   POST [/test_v0.1/expenses/web/index.php]/api/add_receipt  (multipart)
// plus a few helpers for images:
//   GET  /receipts/<id>.svg   GET /uploads/<id>   GET /avatar/<user>.svg
//
// The same class runs inside the app (USE_MOCK_API) and behind a dart:io
// server in backend/bin/server.dart. Keep this file free of Flutter imports.
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'multipart.dart';
import 'receipt_art.dart';

class MockRequest {
  MockRequest({
    required this.method,
    required this.path,
    this.query = const {},
    this.headers = const {},
    List<int>? body,
  }) : body = body ?? const [];

  final String method;
  final String path;
  final Map<String, String> query;

  /// Header names in lower case.
  final Map<String, String> headers;
  final List<int> body;
}

class MockResponse {
  MockResponse(this.status, this.body, {this.contentType = 'application/json; charset=utf-8'});

  factory MockResponse.json(int status, Object data) =>
      MockResponse(status, utf8.encode(jsonEncode(data)));

  final int status;
  final List<int> body;
  final String contentType;

  String get text => utf8.decode(body, allowMalformed: true);
}

class _User {
  _User(this.id, this.email, this.password, this.first, this.family);
  final String id;
  final String email;
  final String password;
  final String first;
  final String family;
  String get name => '$first $family';
}

class _Receipt {
  _Receipt({
    required this.id,
    required this.userId,
    required this.amount,
    required this.shop,
    required this.type,
    required this.date,
    required this.status,
    required this.items,
    required this.seed,
    this.uploadId,
    this.uploadedAt,
  });

  final String id;
  final String userId;
  final int amount;
  final String shop;
  final String type;
  final DateTime date;
  String status;
  final List<String> items;
  final int seed;
  final String? uploadId;
  final DateTime? uploadedAt;
}

class _Upload {
  _Upload(this.bytes, this.contentType);
  final Uint8List bytes;
  final String contentType;
}

/// Receipt status values exactly as the original server spells them.
abstract final class MockStatus {
  static const accept = 'accept';
  static const processing = 'prossing';
  static const reject = 'reject';
}

class MockEngine {
  MockEngine({
    required this.publicBase,
    DateTime Function()? clock,
    this.reviewAfter = const Duration(seconds: 45),
  }) : _clock = clock ?? DateTime.now;

  /// Base used to build image links, e.g. `mock://baitoko` inside the app or
  /// `http://192.168.1.5:8080` for the dart:io server.
  final String publicBase;

  /// New uploads are "reviewed" (accepted) after this long.
  final Duration reviewAfter;

  final DateTime Function() _clock;

  static const apiPrefix = '/test_v0.1/expenses/web/index.php';
  static const demoEmail = 'demo@baitoko.app';
  static const demoPassword = '12345678';

  final _users = <_User>[
    _User('u_hana', demoEmail, demoPassword, 'Hana', 'Sato'),
    _User('u_kenji', 'kenji@baitoko.app', demoPassword, 'Kenji', 'Mori'),
  ];
  final _tokens = <String, String>{};
  final _months = <String, List<_Receipt>>{};
  final _uploads = <String, _Upload>{};
  int _counter = 0;

  // ---------------------------------------------------------------- routing
  MockResponse handle(MockRequest req) {
    var path = req.path;
    if (path.startsWith(apiPrefix)) path = path.substring(apiPrefix.length);
    if (path.length > 1 && path.endsWith('/')) path = path.substring(0, path.length - 1);
    final method = req.method.toUpperCase();

    try {
      if (method == 'OPTIONS') return MockResponse(204, const []);
      if (path == '/' || path == '/health') {
        return MockResponse.json(200, {'status': 'ok', 'service': 'baitoko-expenses-demo'});
      }
      if (path == '/auth/login' && method == 'POST') return _login(req);
      if (path.startsWith('/receipts/') && method == 'GET') return _receiptImage(path);
      if (path.startsWith('/uploads/') && method == 'GET') return _uploadImage(path);
      if (path.startsWith('/avatar/') && method == 'GET') return _avatar(path);

      if (path.startsWith('/api/')) {
        final user = _authorize(req);
        if (user == null) {
          return MockResponse.json(401, {'statusCode': 401, 'message': 'Unauthorized'});
        }
        switch (path) {
          case '/api/get_employee_receipts_list':
            return _list(user, req);
          case '/api/delete_receipt':
            return _delete(user, req);
          case '/api/add_receipt':
            if (method == 'POST') return _add(user, req);
        }
      }
      return MockResponse.json(404, {'statusCode': 404, 'message': 'Not Found'});
    } catch (e) {
      return MockResponse.json(500, {'statusCode': 500, 'message': 'Server error: $e'});
    }
  }

  // -------------------------------------------------------------- auth
  MockResponse _login(MockRequest req) {
    final fields = _formFields(req);
    final email = (fields['email'] ?? '').trim().toLowerCase();
    final password = fields['password'] ?? '';
    final user = _users.where((u) => u.email == email).firstOrNull;
    if (user == null || user.password != password) {
      return MockResponse.json(401, {'statusCode': 401, 'message': 'Unauthorized'});
    }
    final token = 'demo.${user.id}.${_clock().millisecondsSinceEpoch.toRadixString(36)}${_counter++}';
    _tokens[token] = user.id;
    return MockResponse.json(200, {
      'access_token': token,
      'user': {
        '_id': user.id,
        'email': user.email,
        'isActive': true,
        'nameDetails': {'nameKanji': user.first, 'familyNameKanji': user.family},
      },
    });
  }

  _User? _authorize(MockRequest req) {
    final header = req.headers['authorization'] ?? '';
    if (!header.startsWith('Bearer ')) return null;
    final token = header.substring(7).trim();
    final id = _tokens[token] ??
        // Tokens survive a server restart: they carry the user id.
        (token.startsWith('demo.') ? token.split('.').elementAtOrNull(1) : null);
    return _users.where((u) => u.id == id).firstOrNull;
  }

  // -------------------------------------------------------------- receipts
  MockResponse _list(_User user, MockRequest req) {
    final now = _clock();
    final month = int.tryParse(req.query['month'] ?? '') ?? now.month;
    final year = int.tryParse(req.query['year'] ?? '') ?? now.year;
    if (month < 1 || month > 12) {
      return MockResponse.json(400, {'statusCode': 400, 'message': 'month must be 1..12'});
    }
    final receipts = _monthOf(user, year, month);
    _review(receipts);
    receipts.sort((a, b) => b.date.compareTo(a.date));

    int sum(String status) =>
        receipts.where((r) => r.status == status).fold(0, (s, r) => s + r.amount);
    int count(String status) => receipts.where((r) => r.status == status).length;
    final accepted = sum(MockStatus.accept);
    final processing = sum(MockStatus.processing);

    return MockResponse.json(200, {
      'status': 'success',
      'month': '$month',
      'year': '$year',
      'total': accepted + processing,
      'totalAccepted': accepted,
      'balance': processing,
      'lastReceiptDate': receipts.isEmpty ? '' : _day(receipts.first.date),
      'employee': {'name': user.name, 'img': '$publicBase/avatar/${user.id}.svg'},
      'asStatus': {
        'accept': count(MockStatus.accept),
        'prossing': count(MockStatus.processing),
        'reject': count(MockStatus.reject),
      },
      'results': [for (final r in receipts) _json(r)],
    });
  }

  MockResponse _delete(_User user, MockRequest req) {
    final id = req.query['receiptId'] ?? _formFields(req)['receiptId'];
    for (final list in _months.values) {
      final index = list.indexWhere((r) => r.id == id && r.userId == user.id);
      if (index != -1) {
        final removed = list.removeAt(index);
        if (removed.uploadId != null) _uploads.remove(removed.uploadId);
        return MockResponse.json(200, {'status': 'success', 'deleted': id});
      }
    }
    return MockResponse.json(404, {'statusCode': 404, 'message': 'Receipt not found'});
  }

  MockResponse _add(_User user, MockRequest req) {
    final boundary = boundaryOf(req.headers['content-type']);
    if (boundary == null) {
      return MockResponse.json(400, {'statusCode': 400, 'message': 'multipart body expected'});
    }
    final parts = parseMultipart(req.body, boundary);
    final file = parts.where((p) => p.isFile && p.name == 'img').firstOrNull;
    if (file == null || file.bytes.isEmpty) {
      return MockResponse.json(400, {'statusCode': 400, 'message': 'img is required'});
    }
    String field(String name) => parts.where((p) => p.name == name).firstOrNull?.text.trim() ?? '';
    final amount = int.tryParse(field('amount').replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    final shop = field('shopName');
    final type = field('type');
    final now = _clock();
    final uploadId = 'up${now.microsecondsSinceEpoch.toRadixString(36)}${_counter++}';
    final isSvg = (file.contentType ?? '').contains('svg') || (file.filename ?? '').endsWith('.svg');
    _uploads[uploadId] = _Upload(file.bytes, isSvg ? 'image/svg+xml' : (file.contentType ?? 'image/jpeg'));
    final receipt = _Receipt(
      id: 'r${now.microsecondsSinceEpoch.toRadixString(36)}${_counter++}',
      userId: user.id,
      amount: amount,
      shop: shop,
      type: type.isEmpty ? 'other' : type,
      date: now,
      status: MockStatus.processing,
      items: const [],
      seed: now.millisecond,
      uploadId: isSvg ? '$uploadId.svg' : uploadId,
      uploadedAt: now,
    );
    if (isSvg) _uploads['$uploadId.svg'] = _uploads.remove(uploadId)!;
    _monthOf(user, now.year, now.month).insert(0, receipt);
    return MockResponse.json(200, {'status': 'success', 'receipt': _json(receipt)});
  }

  /// Uploads older than [reviewAfter] get a decision, like a manager would.
  void _review(List<_Receipt> receipts) {
    final now = _clock();
    for (final r in receipts) {
      final at = r.uploadedAt;
      if (at != null && r.status == MockStatus.processing && now.difference(at) >= reviewAfter) {
        r.status = r.amount > 0 ? MockStatus.accept : MockStatus.reject;
      }
    }
  }

  Map<String, Object?> _json(_Receipt r) => {
        '_id': r.id,
        'amount': r.amount,
        'shopName': r.shop,
        'type': r.type,
        'date': _day(r.date),
        'time': '${_two(r.date.hour)}:${_two(r.date.minute)}',
        'status': r.status,
        'img': r.uploadId != null ? '$publicBase/uploads/${r.uploadId}' : '$publicBase/receipts/${r.id}.svg',
        'userId': r.userId,
        'editBy': r.status == MockStatus.processing ? '' : 'Accounting',
      };

  // -------------------------------------------------------------- images
  MockResponse _receiptImage(String path) {
    final id = path.substring('/receipts/'.length).replaceAll('.svg', '');
    final r = _findReceipt(id);
    if (r == null) return MockResponse.json(404, {'statusCode': 404, 'message': 'Not Found'});
    final svg = receiptSvg(
      id: r.id,
      shop: r.shop.isEmpty ? 'Receipt' : r.shop,
      date: '${_day(r.date)}  ${_two(r.date.hour)}:${_two(r.date.minute)}',
      amount: r.amount,
      items: r.items.isEmpty ? const ['Item'] : r.items,
      seed: r.seed,
    );
    return MockResponse(200, utf8.encode(svg), contentType: 'image/svg+xml');
  }

  MockResponse _uploadImage(String path) {
    final upload = _uploads[path.substring('/uploads/'.length)];
    if (upload == null) return MockResponse.json(404, {'statusCode': 404, 'message': 'Not Found'});
    return MockResponse(200, upload.bytes, contentType: upload.contentType);
  }

  MockResponse _avatar(String path) {
    final id = path.substring('/avatar/'.length).replaceAll('.svg', '');
    final user = _users.where((u) => u.id == id).firstOrNull;
    return MockResponse(200, utf8.encode(avatarSvg(user?.name ?? '?')), contentType: 'image/svg+xml');
  }

  /// Serves an image link this engine made, without HTTP. Used inside the app.
  MockResponse? asset(String url) {
    if (!url.startsWith(publicBase)) return null;
    return handle(MockRequest(method: 'GET', path: url.substring(publicBase.length)));
  }

  _Receipt? _findReceipt(String id) {
    for (final list in _months.values) {
      for (final r in list) {
        if (r.id == id) return r;
      }
    }
    return null;
  }

  // -------------------------------------------------------------- seed data
  static const _catalog = <String, List<String>>{
    'transport': ['Hikari Taxi', 'Kaze Rail Pass', 'Sora Airport Bus'],
    'meals': ['Umi Ramen', 'Sakura Cafe', 'Bento Corner'],
    'supplies': ['Kami Stationery', 'Pixel Supply Co.'],
    'lodging': ['Fuji Business Inn', 'Hoshi Hotel'],
    'books': ['Midori Books', 'Juku Online Course'],
    'client': ['Tsuki Izakaya', 'Hana Tea House'],
  };
  static const _items = <String, List<String>>{
    'transport': ['Fare', 'Night surcharge', 'Highway toll', 'IC card top-up'],
    'meals': ['Shoyu ramen', 'Gyoza', 'Iced coffee', 'Lunch set', 'Matcha latte'],
    'supplies': ['Notebook A5', 'Gel pens x5', 'USB-C cable', 'Sticky notes'],
    'lodging': ['Single room', 'Breakfast', 'City tax'],
    'books': ['Design handbook', 'Online module', 'Workbook'],
    'client': ['Course menu x3', 'Tea set', 'Service charge'],
  };
  static const _range = <String, List<int>>{
    'transport': [480, 6800],
    'meals': [650, 2600],
    'supplies': [300, 4200],
    'lodging': [7800, 16500],
    'books': [1800, 9600],
    'client': [6400, 21000],
  };

  List<_Receipt> _monthOf(_User user, int year, int month) {
    final key = '${user.id}:$year:$month';
    return _months.putIfAbsent(key, () => _generate(user, year, month));
  }

  List<_Receipt> _generate(_User user, int year, int month) {
    final now = _clock();
    final monthsAgo = (now.year - year) * 12 + (now.month - month);
    if (monthsAgo < 0) return []; // the future has no receipts yet
    final seed = user.id.codeUnits.fold(0, (a, b) => a * 31 + b) ^ (year * 100 + month);
    final rnd = math.Random(seed);
    final lastDay = DateTime(year, month + 1, 0).day;
    final maxDay = monthsAgo == 0 ? now.day : lastDay;
    final count = monthsAgo == 0 ? math.max(3, (maxDay / 3.2).round()) : 7 + rnd.nextInt(5);
    final types = _catalog.keys.toList();
    final out = <_Receipt>[];
    for (var i = 0; i < count; i++) {
      // Taxis and meals are the everyday ones.
      final type = rnd.nextDouble() < 0.55 ? (rnd.nextBool() ? 'transport' : 'meals') : types[rnd.nextInt(types.length)];
      final shops = _catalog[type]!;
      final range = _range[type]!;
      final amount = ((range[0] + rnd.nextInt(range[1] - range[0])) / 10).round() * 10;
      final day = 1 + rnd.nextInt(maxDay);
      var date = DateTime(year, month, day, 8 + rnd.nextInt(13), rnd.nextInt(60));
      if (date.isAfter(now)) date = now.subtract(Duration(minutes: 20 + i * 7));
      final ageDays = now.difference(date).inDays;
      final roll = rnd.nextDouble();
      String status;
      if (monthsAgo >= 2) {
        status = roll < 0.86 ? MockStatus.accept : MockStatus.reject;
      } else if (ageDays <= 4) {
        status = MockStatus.processing;
      } else {
        status = roll < 0.72 ? MockStatus.accept : (roll < 0.84 ? MockStatus.reject : MockStatus.processing);
      }
      final pool = List.of(_items[type]!)..shuffle(rnd);
      out.add(_Receipt(
        id: 'r${year % 100}${_two(month)}${user.id.substring(2, 4)}${(rnd.nextInt(1 << 20)).toRadixString(36)}$i',
        userId: user.id,
        amount: amount,
        shop: shops[rnd.nextInt(shops.length)],
        type: type,
        date: date,
        status: status,
        items: pool.take(1 + rnd.nextInt(math.min(3, pool.length))).toList(),
        seed: rnd.nextInt(1 << 30),
      ));
    }
    return out;
  }

  // -------------------------------------------------------------- helpers
  Map<String, String> _formFields(MockRequest req) {
    final type = req.headers['content-type'] ?? '';
    final text = utf8.decode(req.body, allowMalformed: true);
    if (type.contains('application/json')) {
      final data = jsonDecode(text);
      if (data is Map) return data.map((k, v) => MapEntry('$k', '$v'));
      return {};
    }
    if (type.contains('multipart/form-data')) {
      final boundary = boundaryOf(type);
      if (boundary == null) return {};
      return {for (final p in parseMultipart(req.body, boundary)) if (!p.isFile) p.name: p.text};
    }
    if (text.isEmpty) return Map.of(req.query);
    return Uri.splitQueryString(text);
  }

  static String _two(int v) => v.toString().padLeft(2, '0');
  static String _day(DateTime d) => '${d.year}-${_two(d.month)}-${_two(d.day)}';
}
