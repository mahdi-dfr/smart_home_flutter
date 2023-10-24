import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:turkeysh_smart_home/Controllers/localization_controller.dart';
import 'package:turkeysh_smart_home/Utils/images.dart';
import 'package:turkeysh_smart_home/Utils/styles.dart';

class HeaderSticky extends StatelessWidget {
  final String titleText;

  const HeaderSticky({Key? key, required this.titleText}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    LocalizationController controller = Get.find();
    bool isLtr = controller.isLtr;
    return Container(
      color: Get.theme.scaffoldBackgroundColor,
      child: Row(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: SvgPicture.asset(
              isLtr ? Images.leftDivider : Images.rightDivider,
              color: Get.theme.primaryColor,
            ),
          ),
          Text(
            titleText,
            style: Styles.instance.getHeaderFont(),
          ),
          Expanded(
            child: SvgPicture.asset(
              isLtr ? Images.rightDivider : Images.leftDivider,
              color: Get.theme.primaryColor,
            ),
          ),
        ],
      ).paddingSymmetric(vertical: 10),
    );
  }
}
