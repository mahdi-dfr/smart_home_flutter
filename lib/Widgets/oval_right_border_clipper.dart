import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:turkeysh_smart_home/Controllers/localization_controller.dart';

class OvalRightBorderClipper extends CustomClipper<Path> {
  LocalizationController controller = Get.find();

  @override
  Path getClip(Size size) {
    var path = Path();
    //debugPrint('isLtr+++++:' + controller.isLtr.toString());
    if (controller.isLtr) {
      path.lineTo(0, 0);
      path.lineTo(size.width - 50, 0);
      path.quadraticBezierTo(
          size.width, size.height / 4, size.width, size.height / 2);
      path.quadraticBezierTo(size.width, size.height - (size.height / 4),
          size.width - 40, size.height);
      path.lineTo(0, size.height);
    } else {
      path.moveTo(size.width, 0);
      path.lineTo(size.width, 0);
      path.lineTo(50, 0);
      path.quadraticBezierTo(0, size.height / 4, 0, size.height / 2);
      path.quadraticBezierTo(
          0, size.height - (size.height / 4), 40, size.height);
      path.lineTo(size.width, size.height);
    }
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) {
    return true;
  }
}
