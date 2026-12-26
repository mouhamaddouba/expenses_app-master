import 'package:expenses_app/domain/entities/receipt/receipt_entity.dart';
import 'package:expenses_app/presenter/pages/report/widget/report_detail_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import '../../../constants.dart';

class ReportItemWidget extends StatelessWidget {
  final ReceiptEntity item;
  final int itemIndex;
  final String receiptId;
  final String employeeName;

  ReportItemWidget(
      {required this.itemIndex,
      required this.item,
      required this.receiptId,
      required this.employeeName});

  final Map<String, Color> colors = {
    "accept": Constants.acceptedStatusColor,
    "reject": Constants.rejectStatusColor,
    "prossing": Constants.processingStatusColor,
  };
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        showDialog(
          context: context,
          builder: (BuildContext context) => ReportDetailDialog(
            receiptId: receiptId,
            status: item.status,
            date: item.date,
            image: item.img,
          ),
        );
      },
      child: Container(
        height: 89,
        width: double.infinity,
        color: Constants.backgroundColor,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Expanded(
              flex: 6,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: SvgPicture.asset(
                      "assets/image_black_icon.svg",
                    ),
                  ),
                  Text(
                    "${item.amount}",
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: Color(0xff000000),
                    ),
                  )
                ],
              ),
            ),
            Expanded(
              flex: 4,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "$employeeName",
                    style: TextStyle(
                        color: Color(0xff000000),
                        fontSize: 14,
                        fontWeight: FontWeight.w500),
                  ),
                  SizedBox(
                    height: 5,
                  ),
                  Text(
                    item.date,
                    style: TextStyle(
                        color: Color(0xff000000),
                        fontSize: 14,
                        fontWeight: FontWeight.w400),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 4,
              child: Text(
                item.status,
                style: TextStyle(
                    color: colors[item.status],
                    fontSize: 14,
                    fontWeight: FontWeight.w600),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
