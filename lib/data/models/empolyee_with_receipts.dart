import 'package:expenses_app/data/models/employee_model.dart';
import 'package:expenses_app/data/models/receipt_model.dart';

class EmployeeWithReceipts {
  EmployeeWithReceipts({required this.receipts, required this.employee});

  final EmployeeModel employee;
  final List<ReceiptModel> receipts;
}
