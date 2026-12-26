import 'package:expenses_app/core/errors/exceptions.dart';
import 'package:expenses_app/domain/entities/employee/employee_entity.dart';
import 'package:expenses_app/domain/entities/receipt/receipt_entity.dart';
import 'package:hive_ce/hive.dart';

/// Keeps the last month that was opened, so it can still be read offline.
abstract class EmployeeLocalDataSource {
  Future<bool> saveEmployeeData(EmployeeEntity employee);
  Future<bool> saveReceiptsData(List<ReceiptEntity> receiptList);
  Future<EmployeeEntity?> getEmployeeDataFromLocal();
  Future<List<ReceiptEntity>?> getReceiptDataFromLocal();
  Future<bool> deleteEmployeeData();
  Future<bool> deleteReceiptsData();
  Future<bool> deleteOneReceiptData(String sId);
}

class EmployeeLocalDataSourceImpl extends EmployeeLocalDataSource {
  Box<ReceiptEntity> get _receipts => Hive.box<ReceiptEntity>('receipts');
  Box<EmployeeEntity> get _employees => Hive.box<EmployeeEntity>('employees');

  @override
  Future<bool> deleteReceiptsData() async {
    try {
      await _receipts.clear();
      return true;
    } catch (_) {
      throw DeleteReceiptsException();
    }
  }

  @override
  Future<List<ReceiptEntity>?> getReceiptDataFromLocal() async {
    try {
      return _receipts.isEmpty ? null : _receipts.values.toList();
    } catch (_) {
      throw GetAllReceiptsException();
    }
  }

  @override
  Future<bool> saveReceiptsData(List<ReceiptEntity> receiptList) async {
    try {
      await _receipts.clear();
      // Copies: a HiveObject can live in one box only.
      await _receipts.addAll(receiptList.map((r) => ReceiptEntity(
            sId: r.sId,
            amount: r.amount,
            status: r.status,
            date: r.date,
            img: r.img,
            userId: r.userId,
            shopName: r.shopName,
            type: r.type,
            time: r.time,
          )));
      return true;
    } catch (_) {
      throw SaveReceiptsException();
    }
  }

  @override
  Future<bool> saveEmployeeData(EmployeeEntity employee) async {
    try {
      await _employees.clear();
      await _employees.add(employee);
      return true;
    } catch (_) {
      throw SaveEmployeeDataException();
    }
  }

  @override
  Future<EmployeeEntity?> getEmployeeDataFromLocal() async {
    try {
      return _employees.isEmpty ? null : _employees.values.first;
    } catch (_) {
      throw GetEmployeeDataException();
    }
  }

  @override
  Future<bool> deleteEmployeeData() async {
    try {
      await _employees.clear();
      return true;
    } catch (_) {
      throw DeleteEmployeeDataException();
    }
  }

  @override
  Future<bool> deleteOneReceiptData(String sId) async {
    try {
      final key = _receipts.keys.where((k) => _receipts.get(k)?.sId == sId).firstOrNull;
      if (key == null) return false;
      await _receipts.delete(key);
      return true;
    } catch (_) {
      throw DeleteReceiptsException();
    }
  }
}
