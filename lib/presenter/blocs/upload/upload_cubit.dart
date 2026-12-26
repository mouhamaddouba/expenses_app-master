import 'package:expenses_app/core/failure/failures.dart';
import 'package:expenses_app/domain/entities/receipt_draft.dart';
import 'package:expenses_app/domain/usecases/receipts/add_receipt.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum UploadStatus { idle, sending, sent, failed }

class UploadState {
  const UploadState(this.status, {this.failure});
  final UploadStatus status;
  final AppFailure? failure;
}

class UploadCubit extends Cubit<UploadState> {
  UploadCubit(this._addReceipt) : super(const UploadState(UploadStatus.idle));

  final AddReceipt _addReceipt;

  Future<void> send(ReceiptDraft draft) async {
    emit(const UploadState(UploadStatus.sending));
    final result = await _addReceipt.add(draft);
    emit(result.fold(
      (f) => UploadState(UploadStatus.failed, failure: f),
      (_) => const UploadState(UploadStatus.sent),
    ));
  }

  void reset() => emit(const UploadState(UploadStatus.idle));
}
