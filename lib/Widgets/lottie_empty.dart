import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:turkeysh_smart_home/Utils/images.dart';

class LottieEmpty extends StatelessWidget {
  const LottieEmpty({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Lottie.asset(
      Images.lottieEmpty,
      fit: BoxFit.scaleDown,
    );
  }
}
