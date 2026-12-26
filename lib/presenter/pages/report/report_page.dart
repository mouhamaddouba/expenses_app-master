import 'dart:ui';
import 'package:expenses_app/core/helper/snack_bar_message.dart';
import 'package:expenses_app/data/models/employee_model.dart';
import 'package:expenses_app/data/models/receipt_model.dart';
import 'package:expenses_app/domain/entities/receipt/receipt_entity.dart';
import 'package:expenses_app/presenter/blocs/receipt/receipt_bloc.dart';
import 'package:expenses_app/presenter/constants.dart';
import 'package:expenses_app/presenter/pages/report/widget/report_item_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../injection_container.dart';

class ReportPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<ReceiptBloc>()..add(GetReceiptsEvent(month: '9')),
      child: ReportBlocWidget(),
    );
  }
}

class ReportBlocWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocListener<ReceiptBloc, ReceiptState>(
      listener: (context, state) {
        if (state is ReceiptFailureState) {
          showSnackBarMessage(context, state.message);
        }
      },
      child: BlocBuilder<ReceiptBloc, ReceiptState>(
        builder: (context, state) {
          if (state is ReceiptFailureState) {
            return Center(
              child: Text('some thing went wrong'),
            );
          }
          if (state is GetReceiptsSuccessfully) {
            return ReportBodyPage(
              receipts: state.receipts,
              employeeName: state.employeeName,
            );
          }
          return Center(
              child: CircularProgressIndicator(
            color: Constants.purple,
          ));
        },
      ),
    );
  }
}

class ReportBodyPage extends StatelessWidget {
  final List<ReceiptEntity> receipts;
  final String employeeName;

  ReportBodyPage({required this.receipts, required this.employeeName});

  @override
  Widget build(BuildContext context) {
    return Container(
      child: ListView.separated(
          itemBuilder: (context, index) {
            final item = receipts[index];
            return ReportItemWidget(
              receiptId: receipts[index].sId,
              employeeName: employeeName,
              itemIndex: index,
              item: item,
            );
          },
          separatorBuilder: (context, index) {
            return Divider(
              color: Color(0xFFFFFF),
              height: 1.5,
            );
          },
          itemCount: receipts.length),
    );
  }
}
