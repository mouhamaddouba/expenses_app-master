import 'package:expenses_app/domain/entities/employee/employee_entity.dart';

import 'json_read.dart';

class EmployeeModel extends EmployeeEntity {
  EmployeeModel({
    super.status,
    super.total,
    super.totalAccepted,
    super.balance,
    super.employeeName,
    super.employeeImage,
    super.lastReceiptDate,
    super.rejectStatusNum,
    super.acceptStatusNum,
    super.processingStatusNum,
  });

  factory EmployeeModel.fromJson(Map<String, dynamic> json) {
    final employee = readMap(json['employee']);
    final asStatus = readMap(json['asStatus']);
    return EmployeeModel(
      status: readString(json['status']),
      total: readInt(json['total']),
      totalAccepted: readInt(json['totalAccepted']),
      balance: readInt(json['balance']),
      lastReceiptDate: readString(json['lastReceiptDate']),
      employeeName: readString(employee['name']),
      employeeImage: readString(employee['img']),
      rejectStatusNum: readInt(asStatus['reject']),
      acceptStatusNum: readInt(asStatus['accept']),
      processingStatusNum: readInt(asStatus['prossing'] ?? asStatus['processing']),
    );
  }

  Map<String, dynamic> toJson() => {
        'status': status,
        'total': total,
        'totalAccepted': totalAccepted,
        'balance': balance,
        'lastReceiptDate': lastReceiptDate,
        'employee': {'name': employeeName, 'img': employeeImage},
        'asStatus': {
          'accept': acceptStatusNum,
          'prossing': processingStatusNum,
          'reject': rejectStatusNum,
        },
      };
}
