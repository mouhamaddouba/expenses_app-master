import 'package:expenses_app/core/errors/exceptions.dart';
import 'package:expenses_app/data/models/employee_model.dart';
import 'package:expenses_app/data/models/receipt_model.dart';
import 'package:expenses_app/domain/entities/employee/employee_entity.dart';
import 'package:expenses_app/domain/entities/receipt/receipt_entity.dart';
import 'package:hive/hive.dart';

abstract class EmployeeLocalDataSource {
  Future<bool> saveEmployeeData(EmployeeEntity employee);
  Future<bool> saveReceiptsData(List<ReceiptEntity>? receiptList);
  Future<EmployeeEntity?> getEmployeeDataFromLocal();
  Future<List<ReceiptEntity>?> getReceiptDataFromLocal();
  Future<bool> deleteEmployeeData();
  Future<bool> deleteReceiptsData();
  Future<bool> deleteOneReceiptData(String sId);
  Future<bool> addOneReceiptData(ReceiptModel receipt);
}

class EmployeeLocalDataSourceImpl extends EmployeeLocalDataSource {
  var receiptBox = Hive.box<ReceiptEntity>('receipts');
  var employeeBox = Hive.box<EmployeeEntity>('employees');

  @override
  Future<bool> deleteReceiptsData() async {
    try {
      if (receiptBox.values.length > 0) {
        await receiptBox.clear();
        print('*** (Local) Delete Receipts Successfully');
        return true;
      } else {
        print('*** (Local) There is no Receipts To Delete it');
        return false;
      }
    } catch (e) {
      throw DeleteReceiptsException();
    }
  }

  @override
  Future<List<ReceiptEntity>?> getReceiptDataFromLocal() async {
    try {
      if (receiptBox.values.length > 0) {
        final userdata = receiptBox.values.toList().cast<ReceiptEntity>();
        print('*** (Local) Get Receipts Successfully');
        return userdata;
      } else {
        print("*** (Local) There is no Receipts");
        return null;
      }
    } catch (e) {
      print("*** (Local) Error In Get Receipts");
      throw GetAllReceiptsException();
    }
  }

  @override
  Future<bool> saveReceiptsData(List<ReceiptEntity>? receiptList) async {
    try {
      if (receiptBox.values.length == 0) {
        for (int i = 0; i < receiptList!.length; i++) {
          receiptBox.add(receiptList[i]);
        }
        print('*** (Local) Add Receipts Successfully');
      } else {
        await receiptBox.clear();
        for (int i = 0; i < receiptList!.length; i++) {
          receiptBox.add(receiptList[i]);
        }
        print('*** (Local) Add Receipts Successfully after Delete Previous ');
      }
      return true;
    } catch (e) {
      print("*** (Local) Error In Add Receipts");
      throw SaveReceiptsException();
    }
  }

  @override
  Future<bool> saveEmployeeData(EmployeeEntity employee) async {
    try {
      if (employeeBox.values.length == 0) {
        employeeBox.add(employee);
        print('*** (Local) Add Employee Data Successfully');
      } else {
        await employeeBox.clear();
        employeeBox.add(employee);
        print(
            '*** (Local) Add Employees Successfully after Delete Previous One');
      }

      return true;
    } catch (e) {
      print("*** (Local) Error In Add Employee Data");
      throw SaveEmployeeDataException();
    }
  }

  @override
  Future<EmployeeEntity?> getEmployeeDataFromLocal() async {
    try {
      if (employeeBox.values.length > 0) {
        final userdata = employeeBox.values.toList().cast<EmployeeEntity>();
        print('*** (Local) Get employee data Successfully');
        return userdata[0];
      } else {
        print("*** (Local) There is no Employee Data");
        return null;
      }
    } catch (e) {
      print("*** (Local) Error In Getting Employee Data");
      throw GetEmployeeDataException();
    }
  }

  @override
  Future<bool> deleteEmployeeData() async {
    try {
      if (employeeBox.values.length > 0) {
        await employeeBox.clear();
        print('*** (Local) Delete Smployee Successfully');
        return true;
      } else {
        print('*** (Local) There is no Employee to Delete it');
        return false;
      }
    } catch (e) {
      throw DeleteEmployeeDataException();
    }
  }

  @override
  Future<bool> deleteOneReceiptData(String sId) async {
    try {
      if (receiptBox.values.length > 0) {
        final userdata = receiptBox.values.toList().cast<ReceiptEntity>();
        for (int i = 0; i < userdata.length; i++) {
          if (userdata[i].sId == sId) {
            userdata.remove(userdata[i]);
            await receiptBox.clear();
            for (int i = 0; i < userdata.length; i++) {
              receiptBox.add(userdata[i]);
              print('** Add receiptList ${userdata[i].sId}');
            }
          }
        }
        print('*** (Local) Delete one Receipt From List');
        return true;
      } else {
        print('*** There is no Receipts in list');
        return false;
      }
    } catch (e) {
      throw DeleteReceiptsException();
    }
  }

  @override
  Future<bool> addOneReceiptData(ReceiptModel receipt) async {
    try {
      receiptBox.add(receipt);
      print('*** Add One Receipt to List');
      return true;
    } catch (e) {
      throw UnimplementedError();
    }
  }
}
