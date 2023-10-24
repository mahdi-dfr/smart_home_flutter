import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:turkeysh_smart_home/Controllers/gsm_setting_controller.dart';
import 'package:turkeysh_smart_home/Helpers/route_helper.dart';
import 'package:turkeysh_smart_home/Utils/dimensions.dart';
import 'package:turkeysh_smart_home/Utils/sms_functions.dart';
import 'package:turkeysh_smart_home/Utils/styles.dart';
import 'package:turkeysh_smart_home/Views/Screens/setting/time_update_bottom_sheet.dart';
import 'package:turkeysh_smart_home/Views/base/custom_snackbar.dart';
import 'package:turkeysh_smart_home/Widgets/custom_app_bar.dart';
import 'package:turkeysh_smart_home/Widgets/custom_widget_on_off.dart';

class GSMSettingScreen extends StatelessWidget {
  const GSMSettingScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    GSMSettingController gsmSettingController =
        Get.find<GSMSettingController>();
    gsmSettingController.init();
    return SafeArea(
      child: GetBuilder<GSMSettingController>(
        builder: (controller) {
          return Scaffold(
            body: SingleChildScrollView(
                child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.max,
              children: [
                for (var setting in controller.settingList)
                  SettingItemWidget(
                    hoverColor: Get.theme.primaryColor,
                    title: setting.settingName!.tr,
                    titleTextStyle: Styles.instance.getHeaderFont(),
                    onTap: () {
                      setting.value = !setting.value!;
                      controller.update();
                    },
                    leading:
                        Icon(controller.settingIcons[setting.uniqueId! - 1]),
                    // Optional
                    trailing: CustomWidgetOnOff(
                        onChangeOnOff: (val) {
                          setting.value = !setting.value!;
                          controller.update();
                        },
                        onOffInput: setting.value!), // Optional
                  ),
              ],
            )),
            appBar: CustomAppBar(
              height: Dimensions.defaultAppbarHeightSmall,
              titleWidget: Text('setting_gsm_title'.tr),
            ),
            floatingActionButtonLocation:
                FloatingActionButtonLocation.centerFloat,
            floatingActionButton: Row(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                FloatingActionButton(
                  tooltip: 'set_gsm_board_time'.tr,
                  heroTag: 'twoFAB',
                  onPressed: () async {
                    Get.bottomSheet(const TimeUpdateBottomSheet());
                  },
                  elevation: Dimensions.elevationAppBar,
                  child: const Icon(Icons.watch_later),
                ),
                FloatingActionButton(
                  tooltip: 'send_data_to_gsm_board'.tr,
                  heroTag: 'oneFAB',
                  onPressed: () async {
                    PermissionStatus? sendSMSPermissionStatus =
                        await Permission.sms.status;
                    if (sendSMSPermissionStatus != PermissionStatus.granted) {
                      if (await Permission.speech.isPermanentlyDenied) {
                        // The user opted to never again see the permission request dialog for this
                        // app. The only way to change the permission's status now is to let the
                        // user manually enable it in the system settings.
                        openAppSettings();
                      } else {
                        PermissionStatus permissionStatus =
                            await Permission.sms.request();
                        sendSMSPermissionStatus = permissionStatus;
                        if (sendSMSPermissionStatus ==
                            PermissionStatus.granted) {
                          String result = await SMSFunctions.instance
                              .setSmsBoardSetting(
                                  settingList: controller.settingList);
                          if (result != '') {
                            var check = await Get.toNamed(
                                RouteHelper.getPinPutRoute(),
                                arguments: {'pin_code': result});
                            bool checkCode = (check == null) ? false : check;
                            if (checkCode) {
                              await SMSFunctions.instance.runQuery(result);
                            }
                          }
                        } else {
                          showCustomSnackBar(
                              'app_does_not_allow_to_send_sms'.tr,
                              isError: true);
                        }
                      }
                    } else {
                      String result = await SMSFunctions.instance
                          .setSmsBoardSetting(
                              settingList: controller.settingList);
                      if (result != '') {
                        var check = await Get.toNamed(
                            RouteHelper.getPinPutRoute(),
                            arguments: {'pin_code': result});
                        bool checkCode = (check == null) ? false : check;
                        if (checkCode) {
                          await SMSFunctions.instance.runQuery(result);
                        }
                      }
                    }
                    /*controller.createChangeList(
                    data: controller.settingList,
                    originalData: controller.settingListOriginal);
                Get.bottomSheet(
                    GSMSettingBottomSheet(controller: gsmSettingController),
                    backgroundColor: Colors.transparent,
                    isScrollControlled: true);*/
                  },
                  elevation: Dimensions.elevationAppBar,
                  child: const Icon(Icons.send_to_mobile),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
