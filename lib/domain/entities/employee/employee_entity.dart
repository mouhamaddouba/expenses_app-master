import 'package:hive_ce/hive.dart';

part 'employee_entity.g.dart';

@HiveType(typeId: 2)
class EmployeeEntity {
  @HiveField(0)
  String? status;
  @HiveField(1)
  int? total;
  @HiveField(2)
  int? totalAccepted;
  @HiveField(3)
  int? balance;
  @HiveField(4)
  String? employeeName;
  @HiveField(5)
  String? employeeImage;
  @HiveField(6)
  int? processingStatusNum;
  @HiveField(7)
  int? acceptStatusNum;
  @HiveField(8)
  int? rejectStatusNum;
  @HiveField(9)
  String? lastReceiptDate;

  EmployeeEntity(
      {this.status,
      this.total,
      this.totalAccepted,
      this.balance,
      this.employeeName,
      this.employeeImage,
      this.rejectStatusNum,
      this.acceptStatusNum,
      this.lastReceiptDate,
      this.processingStatusNum});
}
