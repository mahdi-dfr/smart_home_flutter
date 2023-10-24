import 'package:flutter/material.dart';
import 'package:turkeysh_smart_home/Utils/common_functions.dart';

class ImageCustomClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    return CommonFunctions.getPathAppBar(size);
  }

  @override
  bool shouldReclip(covariant CustomClipper oldClipper) {
    // TODO: implement shouldReclip
    return false;
  }
}
