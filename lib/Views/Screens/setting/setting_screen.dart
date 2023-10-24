import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:turkeysh_smart_home/Controllers/setting_controller.dart';
import 'package:turkeysh_smart_home/Utils/dimensions.dart';
import 'package:turkeysh_smart_home/Utils/styles.dart';
import 'package:turkeysh_smart_home/Widgets/custom_app_bar.dart';
import 'package:turkeysh_smart_home/Widgets/custom_widget_on_off.dart';

class SettingScreen extends StatelessWidget {
  const SettingScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    SettingController settingController = Get.find<SettingController>();
    settingController.init();
    return SafeArea(
      child: GetBuilder<SettingController>(
        builder: (controller) {
          return Scaffold(
            body: SingleChildScrollView(
                child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.max,
              children: [
                for (var setting in controller.settingModels)
                  SettingItemWidget(
                    titleTextStyle: Styles.instance.getHeaderFont(),
                    hoverColor: Get.theme.primaryColor,
                    title: setting.settingTitle.tr,
                    //onTap: setting.onChangeOnOff,
                    leading: Icon(setting.settingIcon),
                    // Optional
                    trailing: CustomWidgetOnOff(
                        onChangeOnOff: setting.onChangeOnOff,
                        onOffInput: setting.settingValue), // Optional
                  ),
              ],
            )),
            appBar: CustomAppBar(
              height: Dimensions.defaultAppbarHeightSmall,
              titleWidget: Text(
                'setting'.tr,
                style: Styles.instance.getHeaderFont(),
              ),
            ),
          );
        },
      ),
    );
  }
}
