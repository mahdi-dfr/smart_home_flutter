import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:turkeysh_smart_home/Controllers/gsm_setting_controller.dart';
import 'package:turkeysh_smart_home/Helpers/route_helper.dart';
import 'package:turkeysh_smart_home/Utils/app_constants.dart';
import 'package:turkeysh_smart_home/Utils/common_functions.dart';
import 'package:turkeysh_smart_home/Utils/dimensions.dart';
import 'package:turkeysh_smart_home/Utils/sms_functions.dart';
import 'package:turkeysh_smart_home/Utils/styles.dart';
import 'package:turkeysh_smart_home/Views/base/custom_snackbar.dart';
import 'package:turkeysh_smart_home/Widgets/my_turkeysh_card.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/my_time.dart';

// ignore: must_be_immutable
class TimeUpdateBottomSheet extends StatelessWidget {
  const TimeUpdateBottomSheet({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<GSMSettingController>(
      builder: (logic) {
        return Container(
          width: Dimensions.webMaxWidth,
          height: Get.height * .8,
          padding: const EdgeInsets.symmetric(
              horizontal: Dimensions.paddingSizeSmall),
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
                child: MyTurkeyshCard(
              myWidget: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ListTile(
                    title: Text(
                      'board_time'.tr,
                      style: Styles.instance.getNormalFont(),
                    ),
                    subtitle: Text(MyTime.formatTimeOfDay(logic.boardTime)),
                    trailing: ElevatedButton(
                      onPressed: () async {
                        TimeOfDay? time = await CommonFunctions.selectTime(
                            context, logic.boardTime);
                        if (time != null) {
                          logic.boardTime = time;
                          logic.update();
                        }
                      },
                      child: Text("select_time".tr),
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemBuilder: (context, index) {
                        return RadioListTile(
                          activeColor: Get.theme.primaryColor,
                          value: index,
                          title: Text(
                            AppConstants.wwekDays[index].tr,
                            style: Styles.instance.getNormalFont(),
                          ),
                          onChanged: (val) {
                            logic.boardDay = int.parse(val.toString());
                            logic.update();
                            //debugPrint('days:' + logic.boardDay.toString());
                          },
                          groupValue: logic.boardDay,
                        );
                      },
                      itemCount: AppConstants.wwekDays.length,
                    ),
                  )
                ],
              ),
            )),
            AppButton(
              color: Get.theme.primaryColor,
              textStyle: Get.theme.textTheme.button,
              // Optional
              width: Get.width,
              text: "set_time_to_board".tr,
              onTap: () async {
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
                    if (sendSMSPermissionStatus == PermissionStatus.granted) {
                      String result = await SMSFunctions.instance
                          .setGSMBoardTime(
                              boardId: logic.boardId,
                              boardTime:
                                  MyTime.formatTime4Digit(logic.boardTime),
                              boardDay: logic.boardDay);
                      if (result != '') {
                        var check = await Get.toNamed(
                            RouteHelper.getPinPutRoute(),
                            arguments: {'pin_code': result});
                        bool checkCode = (check == null) ? false : check;
                        if (checkCode) {
                          Get.back();
                          await SMSFunctions.instance.runQuery(result);
                          showCustomSnackBar('time_update_successfully'.tr,
                              isError: false);
                        }
                      }
                    } else {
                      showCustomSnackBar('app_does_not_allow_to_send_sms'.tr);
                    }
                  }
                } else {
                  String result = await SMSFunctions.instance.setGSMBoardTime(
                      boardId: logic.boardId,
                      boardTime: MyTime.formatTime4Digit(logic.boardTime),
                      boardDay: logic.boardDay);
                  if (result != '') {
                    var check = await Get.toNamed(RouteHelper.getPinPutRoute(),
                        arguments: {'pin_code': result});
                    bool checkCode = (check == null) ? false : check;
                    if (checkCode) {
                      Get.back();
                      await SMSFunctions.instance.runQuery(result);
                      showCustomSnackBar('time_update_successfully'.tr,
                          isError: false);
                    }
                  }
                }
              },
            ).paddingSymmetric(
                horizontal: Dimensions.paddingSizeDefault,
                vertical: Dimensions.paddingSizeDefault),
            const SizedBox(height: Dimensions.paddingSizeSmall),
          ]),
        );
      },
    );
  }
}
