import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:expenses_app/core/failure/failures.dart';
import 'package:expenses_app/domain/entities/month_data.dart';
import 'package:expenses_app/domain/entities/receipt/receipt_entity.dart';
import 'package:expenses_app/domain/usecases/receipts/delete_receipt.dart';
import 'package:expenses_app/domain/usecases/receipts/get_month_data.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class MonthEvent {}

class MonthOpened extends MonthEvent {
  MonthOpened({required this.month, required this.year});
  final int month;
  final int year;
}

class MonthRefreshed extends MonthEvent {
  MonthRefreshed({this.silent = false, this.done});
  final bool silent;
  final Completer<void>? done;
}

class ReceiptFilterChanged extends MonthEvent {
  ReceiptFilterChanged(this.status);
  final String? status;
}

class ReceiptRemoved extends MonthEvent {
  ReceiptRemoved(this.receiptId, {this.done});
  final String receiptId;
  final Completer<bool>? done;
}

enum MonthStatus { loading, ready, failure }

class MonthState extends Equatable {
  const MonthState({
    required this.month,
    required this.year,
    this.status = MonthStatus.loading,
    this.data,
    this.filter,
    this.failure,
    this.removing = const {},
  });

  final int month;
  final int year;
  final MonthStatus status;
  final MonthData? data;
  final String? filter;
  final AppFailure? failure;
  final Set<String> removing;

  List<ReceiptEntity> get receipts => data?.receipts ?? const [];

  List<ReceiptEntity> get visible {
    if (filter == null) return receipts;
    return receipts.where((r) => _same(r.status, filter!)).toList();
  }

  static bool _same(String a, String b) {
    String n(String s) => s == 'processing' ? 'prossing' : s;
    return n(a) == n(b);
  }

  int countOf(String status) => receipts.where((r) => _same(r.status, status)).length;

  MonthState copyWith({
    int? month,
    int? year,
    MonthStatus? status,
    MonthData? data,
    bool clearData = false,
    String? filter,
    bool clearFilter = false,
    AppFailure? failure,
    Set<String>? removing,
  }) {
    return MonthState(
      month: month ?? this.month,
      year: year ?? this.year,
      status: status ?? this.status,
      data: clearData ? null : (data ?? this.data),
      filter: clearFilter ? null : (filter ?? this.filter),
      failure: failure,
      removing: removing ?? this.removing,
    );
  }

  @override
  List<Object?> get props => [month, year, status, data, filter, failure, removing];
}

class MonthBloc extends Bloc<MonthEvent, MonthState> {
  MonthBloc(this._getMonth, this._deleteReceipt, {DateTime? now})
      : super(MonthState(month: (now ?? DateTime.now()).month, year: (now ?? DateTime.now()).year)) {
    on<MonthOpened>(_onOpened, transformer: _latest());
    on<MonthRefreshed>(_onRefreshed);
    on<ReceiptFilterChanged>((e, emit) =>
        emit(e.status == null ? state.copyWith(clearFilter: true) : state.copyWith(filter: e.status)));
    on<ReceiptRemoved>(_onRemoved);
  }

  final GetMonthData _getMonth;
  final DeleteReceipt _deleteReceipt;

  /// A new month request replaces one still on its way.
  static EventTransformer<E> _latest<E>() => (events, mapper) => events.asyncExpand(mapper);

  Future<void> _onOpened(MonthOpened e, Emitter<MonthState> emit) async {
    final same = e.month == state.month && e.year == state.year;
    emit(state.copyWith(month: e.month, year: e.year, status: MonthStatus.loading, clearData: !same));
    await _load(emit);
  }

  Future<void> _onRefreshed(MonthRefreshed e, Emitter<MonthState> emit) async {
    if (!e.silent) emit(state.copyWith(status: MonthStatus.loading));
    await _load(emit, keepOnError: e.silent);
    e.done?.complete();
  }

  Future<void> _load(Emitter<MonthState> emit, {bool keepOnError = false}) async {
    final month = state.month;
    final year = state.year;
    final result = await _getMonth(month, year);
    if (month != state.month || year != state.year) return;
    result.fold(
      (f) {
        if (keepOnError && state.data != null) {
          emit(state.copyWith(status: MonthStatus.ready));
        } else {
          emit(state.copyWith(status: MonthStatus.failure, failure: f));
        }
      },
      (data) => emit(state.copyWith(status: MonthStatus.ready, data: data)),
    );
  }

  Future<void> _onRemoved(ReceiptRemoved e, Emitter<MonthState> emit) async {
    emit(state.copyWith(removing: {...state.removing, e.receiptId}));
    final result = await _deleteReceipt.delete(e.receiptId);
    final ok = result.fold((_) => false, (v) => v);
    final removing = {...state.removing}..remove(e.receiptId);
    if (ok && state.data != null) {
      final data = state.data!;
      emit(state.copyWith(
        removing: removing,
        data: MonthData(
          employee: data.employee,
          receipts: data.receipts.where((r) => r.sId != e.receiptId).toList(),
          fromCache: data.fromCache,
        ),
      ));
      e.done?.complete(true);
      add(MonthRefreshed(silent: true));
    } else {
      emit(state.copyWith(removing: removing));
      e.done?.complete(false);
    }
  }
}
