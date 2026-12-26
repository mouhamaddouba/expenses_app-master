import 'package:flutter/cupertino.dart';
import 'package:sleek_circular_slider/sleek_circular_slider.dart';

class Constants {
  //here we should put style for and page element
  static const Color rejectStatusColor = Color(0xffDC3545);
  static const Color acceptedStatusColor = Color(0xff39AC81);
  static const Color processingStatusColor = Color(0xffF4A737);
  static const Color backgroundColor = Color(0xFFEEEEEE);
  static const Color purple = Color(0xFF912069);
  static const Color orange = Color(0xFFFFB74D);
  static const Color cameraBottomBarColor = Color(0xFFF7F7F7);
  static const Color cameraButtonShadowColor = Color(0xFFE5E5E5);
  static const Color confirmationBoxMainTextColor = Color(0xFF333333);
  static const Color confirmationBoxChoiceTextColor = Color(0xFF535556);
  static const Color confirmationBoxChoiceColor = Color(0xFFFFB74D);
  static const Color unselectedLabelColor = Color(0xff8D8D8D);

  static TextStyle balanceTextStyle =
      TextStyle(color: purple, fontSize: 48, fontWeight: FontWeight.w300);
  static TextStyle paidTextStyle =
      TextStyle(color: orange, fontSize: 38, fontWeight: FontWeight.w300);

  static final customSliderWidth =
      CustomSliderWidths(trackWidth: 15, progressBarWidth: 15);
  static final customSliderColors = CustomSliderColors(
    trackColor: Constants.orange,
    progressBarColor: Constants.purple,
    shadowColor: Color(0xff00000047),
    shadowMaxOpacity: 0.1,
    dotColor: Constants.purple,
  );
  static final appearanceStyle = CircularSliderAppearance(
    customWidths: customSliderWidth,
    customColors: customSliderColors,
    size: 300.0,
  );
}
