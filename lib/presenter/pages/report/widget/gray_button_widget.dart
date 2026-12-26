import 'package:expenses_app/domain/entities/user/user_entity.dart';
import 'package:flutter/material.dart';
import 'close_button_widget.dart';
import 'delete_dialog_button.dart';

class GrayButtonWidget extends StatelessWidget {
  final String date;
  final String status;
  final String image;
  final String receiptId;

  const GrayButtonWidget(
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
            ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: Image.asset(
                'assets/photo.jpg',
                width: 175.66,
                height: 219.34,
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
              child: DeleteDialogButton(
                receiptId: receiptId,
                image: image,
                date: date,
                status: status,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
