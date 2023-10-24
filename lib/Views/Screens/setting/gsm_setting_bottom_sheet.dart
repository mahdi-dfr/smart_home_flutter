import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:turkeysh_smart_home/Controllers/gsm_setting_controller.dart';
import 'package:turkeysh_smart_home/Utils/dimensions.dart';
import 'package:turkeysh_smart_home/Widgets/custom_widget_on_off.dart';

// ignore: must_be_immutable
class GSMSettingBottomSheet extends StatelessWidget {
  GSMSettingController controller;

  GSMSettingBottomSheet({Key? key, required this.controller}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: Dimensions.webMaxWidth,
      height: Get.height * .8,
      padding:
          const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        color: Theme.of(context).cardColor,
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        InkWell(
          onTap: () => Get.back(),
          child: const Icon(Icons.keyboard_arrow_down_rounded, size: 30),
        ),
        const SizedBox(height: Dimensions.paddingSizeExtraSmall),
        Expanded(
          child: SingleChildScrollView(
              child: IgnorePointer(
            ignoring: true,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.max,
              children: [
                for (int index in controller.changes)
                  SettingItemWidget(
                    hoverColor: Get.theme.primaryColor,
                    title: controller.settingList[index].settingName!.tr,
                    onTap: () {},
                    leading: Icon(controller.settingIcons[index]),
                    // Optional
                    trailing: CustomWidgetOnOff(
                        onChangeOnOff: (val) {},
                        onOffInput:
                            controller.settingList[index].value!), // Optional
                  ),
              ],
            ),
          )),
        ),
        Row(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: AppButton(
                color: Get.theme.primaryColor,
                textStyle: Get.theme.textTheme.button, // Optional
                width: Get.width,
                text: "send_changes".tr,
                onTap: () {},
              ).paddingSymmetric(
                  horizontal: Dimensions.paddingSizeDefault,
                  vertical: Dimensions.paddingSizeExtraSmall),
            ),
          ],
        ),
        const SizedBox(height: Dimensions.paddingSizeSmall),
      ]),
    );
  }
}
