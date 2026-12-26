import 'package:cached_network_image/cached_network_image.dart';
import 'package:expenses_app/core/helper/snack_bar_message.dart';
import 'package:expenses_app/presenter/blocs/receipt/receipt_bloc.dart';
import 'package:expenses_app/presenter/pages/report/widget/close_button_widget.dart';
import 'package:expenses_app/presenter/pages/report/widget/complete_and_go_back_dialog.dart';
import 'package:expenses_app/presenter/pages/report/widget/gray_button_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../injection_container.dart';
import '../../../constants.dart';

class DeleteItemDialog extends StatelessWidget {
  final String date;
  final String status;
  final String image;
  final String receiptId;

  const DeleteItemDialog(
      {required this.status,
      required this.date,
      required this.image,
      required this.receiptId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<ReceiptBloc>(),
      child: DeleteItemDialogBloc(
        receiptId: receiptId,
        date: date,
        image: image,
        status: status,
      ),
    );
  }
}

class DeleteItemDialogBloc extends StatelessWidget {
  final String date;
  final String status;
  final String image;
  final String receiptId;

  DeleteItemDialogBloc({
    required this.date,
    required this.status,
    required this.image,
    required this.receiptId,
  });

  @override
  Widget build(BuildContext context) {
    final receiptBloc = BlocProvider.of<ReceiptBloc>(context);
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      elevation: 0.0,
      backgroundColor: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.5),
                spreadRadius: 5,
                blurRadius: 7,
                offset: Offset(0, 3),
              ),
            ]),
        padding: EdgeInsets.all(15),
        height: 385,
        width: 247,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CloseButtonWidget(),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: CachedNetworkImage(
                  imageUrl: image,
                  placeholder: (context, url) => Center(
                    child: CircularProgressIndicator(
                      color: Constants.purple,
                    ),
                  ),
                  errorWidget: (context, url, error) => Icon(Icons.error),
                ),
              ),
            ),
            SizedBox(
              height: 10,
            ),
            Text(
              'Do You Want Delete This ?',
              style: TextStyle(
                color: Color(0xff000000),
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(
              height: 15,
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 90,
                  height: 35,
                  decoration:
                      BoxDecoration(borderRadius: BorderRadius.circular(10)),
                  child: ElevatedButton(
                      style: ButtonStyle(
                        backgroundColor:
                            MaterialStateProperty.all<Color>(Color(0xffFFFFFF)),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        showDialog(
                          context: context,
                          builder: (BuildContext context) => GrayButtonWidget(
                            receiptId: receiptId,
                            date: date,
                            status: status,
                            image: image,
                          ),
                        );
                      },
                      child: Text(
                        'No',
                        style: TextStyle(
                          color: Color(0xff535556),
                          fontSize: 13,
                        ),
                      )),
                ),
                SizedBox(
                  width: 50,
                ),
                Container(
                  width: 90,
                  height: 35,
                  decoration:
                      BoxDecoration(borderRadius: BorderRadius.circular(10)),
                  child: ElevatedButton(
                      style: ButtonStyle(
                        backgroundColor:
                            MaterialStateProperty.all<Color>(Color(0xffDC3545)),
                      ),
                      onPressed: () {
                        receiptBloc
                            .add(DeleteReceiptEvent(receiptId: receiptId));
                      },
                      child: BlocListener<ReceiptBloc, ReceiptState>(
                        listener: (context, state) {
                          if (state is ReceiptFailureState) {
                            showSnackBarMessage(context, state.message);
                          }
                          if (state is DeleteReceiptsSuccessfully) {
                            Navigator.pop(context);
                            showDialog(
                                context: context,
                                builder: (BuildContext context) =>
                                    CompleteAndGoBackDialog());
                          }
                        },
                        child: BlocBuilder<ReceiptBloc, ReceiptState>(
                          builder: (context, state) {
                            return state is ReceiptLoadingState
                                ? Center(
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(
                                    'Yes',
                                    style: TextStyle(
                                      color: Color(0xffFFFFFF),
                                      fontSize: 13,
                                    ),
                                  );
                          },
                        ),
                      )),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
