import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:get/get.dart';
import 'package:turkeysh_smart_home/Controllers/localization_controller.dart';
import 'package:turkeysh_smart_home/Utils/dimensions.dart';
import 'package:turkeysh_smart_home/Utils/images.dart';

class MyTurkeyshCard extends StatelessWidget {
  final Widget myWidget;
  final bool isSlidable;
  final ActionPane? actionPane;
  final Widget? cornerLeftWidget;
  final Widget? cornerRightWidget;
  final double imageHeight;
  final double imageWidth;
  final double imageLeft;
  final double imageRight;

  const MyTurkeyshCard(
      {Key? key,
      required this.myWidget,
      this.imageHeight = 200,
      this.imageWidth = 200,
      this.imageLeft = -80,
      this.imageRight = -80,
      this.isSlidable = true,
      this.actionPane,
      this.cornerLeftWidget,
      this.cornerRightWidget})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    LocalizationController controller = Get.find();
    Widget stack = Stack(
      children: [
        cornerRightWidget == null
            ? const SizedBox()
            : Positioned(
                top: 0,
                right: 0,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
                  decoration: BoxDecoration(
                      color: Get.theme.primaryColor,
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(Dimensions.radiusLarge),
                      ) // green shaped
                      ),
                  child: cornerRightWidget,
                ),
              ),
        cornerLeftWidget == null
            ? const SizedBox()
            : Positioned(
                top: 0,
                left: 0,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
                  decoration: BoxDecoration(
                      color: Get.theme.primaryColor,
                      borderRadius: const BorderRadius.only(
                        bottomRight: Radius.circular(Dimensions.radiusLarge),
                      ) // green shaped
                      ),
                  child: cornerLeftWidget,
                ),
              ),
        Positioned(
          left: controller.isLtr ? null : imageLeft,
          right: controller.isLtr ? imageLeft : null,
          bottom: imageRight,
          child: Transform(
            alignment: Alignment.center,
            transform: Matrix4.rotationY(controller.isLtr ? math.pi : 0),
            child: Container(
              height: imageHeight,
              width: imageWidth,
              decoration: BoxDecoration(
                image: DecorationImage(
                    image: AssetImage(
                        (Get.isDarkMode ? Images.logoDark : Images.logo)),
                    fit: BoxFit.cover,
                    opacity: 0.05),
              ),
            ),
          ),
        ),
        myWidget,
      ],
    );
    Widget child = isSlidable
        ? Slidable(endActionPane: actionPane, closeOnScroll: true, child: stack)
        : stack;
    return Card(
      child: child,
    ).paddingSymmetric(
        vertical: Dimensions.paddingSizeExtraSmall / 2,
        horizontal: Dimensions.paddingSizeDefault);
  }
}
