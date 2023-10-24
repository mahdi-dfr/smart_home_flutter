import 'package:flutter/material.dart';
import 'package:turkeysh_smart_home/Utils/common_functions.dart';

class ImageRectClipper extends CustomClipper<Rect> {
  @override
  Rect getClip(Size size) {
    return CommonFunctions.getOvalRect(size);
  }

  @override
  bool shouldReclip(covariant CustomClipper oldClipper) {
    // TODO: implement shouldReclip
    return false;
  }
}
