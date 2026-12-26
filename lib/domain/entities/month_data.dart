import 'employee/employee_entity.dart';
import 'receipt/receipt_entity.dart';

/// One month as the server sends it: the summary and its receipts.
class MonthData {
  const MonthData({required this.employee, required this.receipts, this.fromCache = false});

  final EmployeeEntity employee;
  final List<ReceiptEntity> receipts;

  /// True when it came from the phone because there was no connection.
  final bool fromCache;
}
