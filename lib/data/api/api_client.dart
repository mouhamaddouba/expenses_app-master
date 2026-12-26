import 'package:expenses_app/core/helper/shared_prefrences.dart';
import 'package:expenses_app/core/settings.dart';
import 'package:expenses_app/domain/entities/receipt_draft.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import 'api_constants.dart';

/// Every call goes through the injected client, so the built-in demo backend
/// (or a test) can answer it.
class ApiClient {
  ApiClient(this._client);

  final http.Client _client;
  static const _timeout = Duration(seconds: 20);

  Future<Map<String, String>> _auth() async {
    final token = await spGetValue(Settings.ACCESS_TOKEN);
    return {'Authorization': 'Bearer ${token ?? ''}'};
  }

  Future<http.Response> login(String email, String password) {
    final url = Uri.parse(ApiConstants.authBaseUrl + ApiConstants.login);
    return _client.post(url, body: {'email': email, 'password': password}).timeout(_timeout);
  }

  Future<http.Response> getEmployeeDataAndReceipt({required int month, required int year}) async {
    final userId = await spGetValue(Settings.USER_ID);
    final uri = Uri.parse(ApiConstants.apiBaseUrl + ApiConstants.receiptsList).replace(
      queryParameters: {'userId': userId ?? '', 'month': '$month', 'year': '$year'},
    );
    return _client.get(uri, headers: await _auth()).timeout(_timeout);
  }

  Future<http.Response> deleteReceipt({required String receiptId}) async {
    final uri = Uri.parse(ApiConstants.apiBaseUrl + ApiConstants.deleteReceipt)
        .replace(queryParameters: {'receiptId': receiptId});
    return _client.get(uri, headers: await _auth()).timeout(_timeout);
  }

  Future<http.Response> addReceipt(ReceiptDraft draft) async {
    final uri = Uri.parse(ApiConstants.apiBaseUrl + ApiConstants.addReceipt);
    final request = http.MultipartRequest('POST', uri)
      ..headers.addAll(await _auth())
      ..fields['amount'] = '${draft.amount}'
      ..fields['shopName'] = draft.shopName.isEmpty ? ' ' : draft.shopName
      ..fields['type'] = draft.type
      ..files.add(http.MultipartFile.fromBytes(
        'img',
        draft.bytes,
        filename: draft.filename,
        contentType: MediaType.parse(draft.contentType),
      ));
    final streamed = await _client.send(request).timeout(const Duration(seconds: 60));
    return http.Response.fromStream(streamed);
  }
}
