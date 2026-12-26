import 'package:expenses_app/presenter/pages/report/widget/delete_item_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class DeleteDialogButton extends StatefulWidget {
  final String status;
  final String date;
  final String image;
  final String receiptId;

  DeleteDialogButton(
      {required this.status,
      required this.date,
      required this.image,
      required this.receiptId});
  @override
  _DeleteDialogButtonState createState() => _DeleteDialogButtonState();
}

class _DeleteDialogButtonState extends State<DeleteDialogButton> {
  bool isSmall = true;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() {
          isSmall = !isSmall;
        });
      },
      child: AnimatedContainer(
        duration: Duration(microseconds: 120),
        curve: Curves.easeIn,
        width: isSmall ? 32 : 118,
        height: 32,
        decoration: BoxDecoration(
          border: Border.all(color: Color(0xffE5E5E5), width: 1),
          borderRadius: BorderRadius.circular(10),
          color: Color(0xffFFFFFF),
          boxShadow: [
            BoxShadow(
              spreadRadius: 2,
              blurRadius: 7,
              offset: Offset(0, 3),
              color: Color(0xffd3d3d3),
            ),
          ],
        ),
        child: (isSmall)
            ? DeleteButtonBeforeAnimation()
            : DeleteButtonAfterAnimation(
                date: widget.date,
                status: widget.status,
                image: widget.image,
                receiptId: widget.receiptId,
              ),
      ),
    );
  }
}

class DeleteButtonBeforeAnimation extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(8),
      width: 32,
      height: 32,
      child: SvgPicture.asset(
        'assets/delete_icon.svg',
        width: 14.36,
        height: 14.36,
        color: Color(0xff444444),
      ),
      decoration: BoxDecoration(
        border: Border.all(color: Color(0xffE5E5E5), width: 1),
        borderRadius: BorderRadius.circular(10),
        color: Color(0xffFFFFFF),
        boxShadow: [
          BoxShadow(
            spreadRadius: 2,
            blurRadius: 7,
            offset: Offset(0, 3),
            color: Color(0xffd3d3d3),
          ),
        ],
      ),
    );
  }
}

class DeleteButtonAfterAnimation extends StatefulWidget {
  final String status;
  final String date;
  final String image;
  final String receiptId;

  DeleteButtonAfterAnimation(
      {required this.status,
      required this.date,
      required this.image,
      required this.receiptId});

  @override
  _DeleteButtonAfterAnimationState createState() =>
      _DeleteButtonAfterAnimationState();
}

class _DeleteButtonAfterAnimationState
    extends State<DeleteButtonAfterAnimation> {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 118,
      height: 32,
      decoration: BoxDecoration(
        border: Border.all(color: Color(0xffE5E5E5), width: 1),
        borderRadius: BorderRadius.circular(10),
        color: Color(0xffDC3545),
      ),
      child: Center(
        child: FittedBox(
          child: GestureDetector(
            onTap: () {
              showDialog(
                context: context,
                builder: (BuildContext context) => DeleteItemDialog(
                  receiptId: widget.receiptId,
                  status: widget.status,
                  date: widget.date,
                  image: widget.image,
                ),
              );
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SvgPicture.asset(
                  'assets/delete_icon.svg',
                  width: 22,
                  height: 22,
                  color: Color(0xffFFFFFF),
                ),
                SizedBox(
                  width: 15,
                ),
                Text(
                  'Delete',
                  style: TextStyle(
                    color: Color(0xffFFFFFF),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
