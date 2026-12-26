import 'package:dartz/dartz.dart';
import 'package:expenses_app/core/failure/failures.dart';
import 'package:expenses_app/domain/entities/month_data.dart';
import 'package:expenses_app/domain/repositories/receipt_repository.dart';

class GetMonthData {
  GetMonthData(this.repository);

  final EmployeeRepository repository;

  Future<Either<AppFailure, MonthData>> call(int month, int year) => repository.getMonth(month, year);
}
