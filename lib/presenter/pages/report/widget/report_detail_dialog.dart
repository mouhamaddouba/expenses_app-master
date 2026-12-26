import 'package:cached_network_image/cached_network_image.dart';
import 'package:expenses_app/presenter/constants.dart';
import 'package:expenses_app/presenter/pages/report/widget/delete_dialog_button.dart';
import 'package:expenses_app/presenter/pages/report/widget/close_button_widget.dart';
import 'package:flutter/material.dart';

class ReportDetailDialog extends StatelessWidget {
  final String image;
  final String date;
  final String status;
  final String receiptId;

  ReportDetailDialog(
      {required this.date,
      required this.status,
      required this.image,
      required this.receiptId});
  @override
  Widget build(BuildContext context) {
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
            Column(
              children: [
                Text(
                  status,
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xffF4A737),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(
                  height: 10,
                ),
                Text(
                  'Send :' + date + '12:00',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xff000000),
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
            SizedBox(
              height: 15,
            ),
            Align(
              alignment: Alignment.bottomLeft,
              child: (status == "accept")
                  ? SizedBox()
                  : DeleteDialogButton(
                      receiptId: receiptId,
                      status: status,
                      date: date,
                      image: image,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
