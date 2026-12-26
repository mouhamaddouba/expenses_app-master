import 'dart:convert';

import 'package:expenses_app/core/errors/exceptions.dart';
import 'package:expenses_app/data/api/api_client.dart';
import 'package:expenses_app/data/models/employee_model.dart';
import 'package:expenses_app/data/models/empolyee_with_receipts.dart';
import 'package:expenses_app/data/models/receipt_model.dart';
import 'package:expenses_app/domain/entities/receipt_draft.dart';

abstract class EmployeeRemotelyDataSource {
  Future<bool> addReceipt(ReceiptDraft draft);
  Future<bool> deleteReceipt(String receiptId);
  Future<EmployeeWithReceipts> getEmployeeReceiptsData(int month, int year);
}

class EmployeeRemotelyDataSourceImpl extends EmployeeRemotelyDataSource {
  EmployeeRemotelyDataSourceImpl({required this.client});

  final ApiClient client;

  @override
  Future<bool> addReceipt(ReceiptDraft draft) async {
    try {
      final response = await client.addReceipt(draft);
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (_) {
      throw AddReceiptException();
    }
  }

  @override
  Future<EmployeeWithReceipts> getEmployeeReceiptsData(int month, int year) async {
    final response = await _guard(() => client.getEmployeeDataAndReceipt(month: month, year: year));
    if (response.statusCode != 200) throw ServerException();
    try {
      final decoded = json.decode(response.body) as Map<String, dynamic>;
      final results = decoded['results'];
      final receipts = results is List
          ? results.whereType<Map>().map((e) => ReceiptModel.fromJson(e.cast<String, dynamic>())).toList()
          : <ReceiptModel>[];
      return EmployeeWithReceipts(receipts: receipts, employee: EmployeeModel.fromJson(decoded));
    } catch (_) {
      throw GetAllReceiptsException();
    }
  }

  @override
  Future<bool> deleteReceipt(String receiptId) async {
    final response = await _guard(() => client.deleteReceipt(receiptId: receiptId));
    if (response.statusCode == 200 || response.statusCode == 204) return true;
    throw DeleteReceiptException();
  }

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } catch (_) {
      throw ServerException();
    }
  }
}
