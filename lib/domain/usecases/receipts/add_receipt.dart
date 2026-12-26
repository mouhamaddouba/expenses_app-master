import 'package:dartz/dartz.dart';
import 'package:expenses_app/core/failure/failures.dart';
import 'package:expenses_app/domain/entities/receipt_draft.dart';
import 'package:expenses_app/domain/repositories/receipt_repository.dart';

class AddReceipt {
  AddReceipt(this.receiptRepository);

  final EmployeeRepository receiptRepository;

  Future<Either<AppFailure, bool>> add(ReceiptDraft draft) => receiptRepository.addReceipt(draft);
}
