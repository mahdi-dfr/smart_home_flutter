import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showcaseview/showcaseview.dart';

class MyShowCase extends StatelessWidget {
  const MyShowCase(
      {Key? key,
      required this.myKey,
      required this.child,
      required this.description,
      this.blur = 1,
      this.title,
      this.bgColor,
      this.textColor = Colors.white})
      : super(key: key);
  final GlobalKey myKey;
  final Widget child;
  final String description;
  final String? title;
  final Color? bgColor;
  final Color textColor;
  final double blur;

  @override
  Widget build(BuildContext context) {
    return Showcase(
      key: myKey,
      child: child,
      description: description,
      blurValue: blur,
      textColor: textColor,
      title: title,
      showcaseBackgroundColor: bgColor ?? Get.theme.primaryColor,
    );
  }
}
