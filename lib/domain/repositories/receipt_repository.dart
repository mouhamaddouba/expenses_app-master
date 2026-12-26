import 'package:dartz/dartz.dart';
import 'package:expenses_app/core/failure/failures.dart';
import 'package:expenses_app/domain/entities/month_data.dart';
import 'package:expenses_app/domain/entities/receipt_draft.dart';

abstract class EmployeeRepository {
  Future<Either<AppFailure, bool>> addReceipt(ReceiptDraft draft);
  Future<Either<AppFailure, bool>> deleteReceipt(String receiptId);
  Future<Either<AppFailure, MonthData>> getMonth(int month, int year);
}
