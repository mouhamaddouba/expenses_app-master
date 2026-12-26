import 'dart:ui';
import 'package:expenses_app/core/helper/snack_bar_message.dart';
import 'package:expenses_app/data/models/employee_model.dart';
import 'package:expenses_app/domain/entities/employee/employee_entity.dart';
import 'package:expenses_app/domain/entities/receipt/receipt_entity.dart';
import 'package:expenses_app/domain/entities/user/user_entity.dart';
import 'package:expenses_app/presenter/blocs/receipt/receipt_bloc.dart';
import 'package:expenses_app/presenter/constants.dart';
import 'package:expenses_app/presenter/pages/balance/widget/sleek_circular_slider_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sleek_circular_slider/sleek_circular_slider.dart';

import '../../../injection_container.dart';

class BalancePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocProvider(
        create: (context) =>
            sl<ReceiptBloc>()..add(GetEmployeeEvent(month: "9")),
        child: BalanceBlocPage(),
      ),
    );
  }
}

class BalanceBlocPage extends StatelessWidget {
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
          if (state is GetEmployeeSuccessfully) {
            return BalancePageBody(
              employeeData: state.employeeData,
            );
          }
          return Center(
            child: CircularProgressIndicator(
              color: Constants.purple,
            ),
          );
        },
      ),
    );
  }
}

class BalancePageBody extends StatelessWidget {
  final EmployeeEntity employeeData;

  BalancePageBody({required this.employeeData});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: Color(0xffEEEEEE),
        child: Center(
          child: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'August-Total Reimbursement',
                  style: TextStyle(
                      color: Color(0xff707070),
                      fontSize: 18,
                      fontWeight: FontWeight.w600),
                ),
                Text(
                  "¥ ${employeeData.total}",
                  style: TextStyle(
                    color: Color(0xff333333),
                    fontSize: 28,
                  ),
                ),
                SizedBox(
                  height: 25,
                ),
                SleekCircularSliderWidget(
                  balance: employeeData.balance ?? 0,
                  paid: employeeData.totalAccepted ?? 0,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Last Update:',
                      style: TextStyle(
                          color: Color(0xff8D8D8D),
                          fontSize: 15,
                          fontWeight: FontWeight.w700),
                    ),
                    SizedBox(
                      height: 15,
                    ),
                    Text(
                      '${employeeData.lastReceiptDate}',
                      style: TextStyle(
                          color: Color(0xff6a6a6a),
                          fontSize: 15,
                          fontWeight: FontWeight.w500),
                    )
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
