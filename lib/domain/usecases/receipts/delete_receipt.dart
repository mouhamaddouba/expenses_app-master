import 'package:dartz/dartz.dart';
import 'package:expenses_app/core/failure/failures.dart';
import 'package:expenses_app/domain/repositories/receipt_repository.dart';

class DeleteReceipt {
  DeleteReceipt(this.receiptRepository);

  final EmployeeRepository receiptRepository;

  Future<Either<AppFailure, bool>> delete(String receiptId) => receiptRepository.deleteReceipt(receiptId);
}
