import 'package:dartz/dartz.dart';
import 'package:expenses_app/core/errors/exceptions.dart';
import 'package:expenses_app/core/failure/failures.dart';
import 'package:expenses_app/core/helper/shared_prefrences.dart';
import 'package:expenses_app/core/network/network_info.dart';
import 'package:expenses_app/core/settings.dart';
import 'package:expenses_app/data/data_sources/local_data_sources/employee_local_data_source.dart';
import 'package:expenses_app/data/data_sources/remotely_data_sources/employee_remotely_data_source.dart';
import 'package:expenses_app/domain/entities/month_data.dart';
import 'package:expenses_app/domain/entities/receipt_draft.dart';
import 'package:expenses_app/domain/repositories/receipt_repository.dart';

class EmployeeRepositoryImpl extends EmployeeRepository {
  EmployeeRepositoryImpl({
    required this.networkInfo,
    required this.employeeLocalDataSource,
    required this.receiptRemotelyDataSource,
  });

  final NetworkInfo networkInfo;
  final EmployeeRemotelyDataSource receiptRemotelyDataSource;
  final EmployeeLocalDataSource employeeLocalDataSource;

  @override
  Future<Either<AppFailure, bool>> addReceipt(ReceiptDraft draft) async {
    if (!await networkInfo.isConnected()) return Left(NoInternetFailure());
    try {
      final added = await receiptRemotelyDataSource.addReceipt(draft);
      return added ? const Right(true) : Left(AddReceiptFailure());
    } on AddReceiptException {
      return Left(AddReceiptFailure());
    }
  }

  @override
  Future<Either<AppFailure, MonthData>> getMonth(int month, int year) async {
    final key = '$year-$month';
    if (await networkInfo.isConnected()) {
      try {
        final data = await receiptRemotelyDataSource.getEmployeeReceiptsData(month, year);
        try {
          await employeeLocalDataSource.saveEmployeeData(data.employee);
          await employeeLocalDataSource.saveReceiptsData(data.receipts);
          await spSetValue(Settings.CACHED_MONTH, key);
        } catch (_) {
          // The cache is a nice-to-have.
        }
        return Right(MonthData(employee: data.employee, receipts: data.receipts));
      } on ServerException {
        return _fromCache(key, ServerFailure());
      } on GetAllReceiptsException {
        return Left(GetAllReceiptsFailure());
      }
    }
    return _fromCache(key, NoInternetFailure());
  }

  Future<Either<AppFailure, MonthData>> _fromCache(String key, AppFailure otherwise) async {
    try {
      if (await spGetValue(Settings.CACHED_MONTH) != key) return Left(otherwise);
      final employee = await employeeLocalDataSource.getEmployeeDataFromLocal();
      if (employee == null) return Left(otherwise);
      final receipts = await employeeLocalDataSource.getReceiptDataFromLocal() ?? [];
      return Right(MonthData(employee: employee, receipts: receipts, fromCache: true));
    } catch (_) {
      return Left(otherwise);
    }
  }

  @override
  Future<Either<AppFailure, bool>> deleteReceipt(String receiptId) async {
    if (!await networkInfo.isConnected()) return Left(NoInternetFailure());
    try {
      final deleted = await receiptRemotelyDataSource.deleteReceipt(receiptId);
      try {
        await employeeLocalDataSource.deleteOneReceiptData(receiptId);
      } catch (_) {}
      return Right(deleted);
    } on ServerException {
      return Left(ServerFailure());
    } on DeleteReceiptException {
      return Left(DeleteReceiptFailure());
    }
  }
}
