import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:turkeysh_smart_home/Controllers/device_list_controller.dart';
import 'package:turkeysh_smart_home/Helpers/database_helper.dart';
import 'package:turkeysh_smart_home/Helpers/route_helper.dart';
import 'package:turkeysh_smart_home/Utils/common_functions.dart';
import 'package:turkeysh_smart_home/Utils/dimensions.dart';
import 'package:turkeysh_smart_home/Utils/sms_functions.dart';
import 'package:turkeysh_smart_home/Utils/styles.dart';
import 'package:turkeysh_smart_home/Views/base/custom_snackbar.dart';
import 'package:turkeysh_smart_home/Widgets/custom_widget_on_off.dart';
import 'package:turkeysh_smart_home/Widgets/device/time_select_bottom_sheet.dart';
import 'package:turkeysh_smart_home/Widgets/my_turkeysh_card.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/my_time.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/relay_1_time_with_device.dart';

// ignore: must_be_immutable
class Relay1TimeWidget extends StatelessWidget {
  late Relay1TimeWithDevice relay1Time;
  late ValueChanged<bool?> onChangeTime1Chk;
  bool isSlidable;
  DeviceListController controller;

  Relay1TimeWidget(
      {Key? key,
      required this.relay1Time,
      this.isSlidable = true,
      required this.onChangeTime1Chk,
      required this.controller})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    Widget child = Padding(
      padding: const EdgeInsets.only(
          top: Dimensions.paddingSizeExtraLarge,
          left: Dimensions.paddingSizeDefault,
          right: Dimensions.paddingSizeDefault,
          bottom: Dimensions.paddingSizeDefault),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            onTap: () async {
              bool res = await CommonFunctions.sendOnOffDevice(
                  context: context,
                  controller: controller,
                  deviceKindId: relay1Time.device!.deviceKindId,
                  deviceKindIdId: relay1Time.device!.deviceKindIdId!,
                  boardId: relay1Time.relay1TimeEntity.boardId,
                  nodeUniqueId: relay1Time.relay1TimeEntity.uniqueId!,
                  val: !(relay1Time.relay1TimeEntity.isOn ?? false));
              if (res) {
                relay1Time.relay1TimeEntity.isOn =
                    !(relay1Time.relay1TimeEntity.isOn!);
              }
              controller.update();
            },
            title: Text(relay1Time.device!.deviceName),
            trailing: CustomWidgetOnOff(
                onChangeOnOff: (val) async {
                  bool res = await CommonFunctions.sendOnOffDevice(
                      context: context,
                      controller: controller,
                      deviceKindId: relay1Time.device!.deviceKindId,
                      deviceKindIdId: relay1Time.device!.deviceKindIdId!,
                      boardId: relay1Time.relay1TimeEntity.boardId,
                      nodeUniqueId: relay1Time.relay1TimeEntity.uniqueId!,
                      val: val);
                  if (res) {
                    relay1Time.relay1TimeEntity.isOn =
                        !(relay1Time.relay1TimeEntity.isOn!);
                  }
                  controller.update();
                },
                onOffInput: relay1Time.relay1TimeEntity.isOn!),
          ),
          IgnorePointer(
            ignoring: !relay1Time.timeEnabled,
            child: ExpansionTile(
              initiallyExpanded:
                  relay1Time.timeEnabled && relay1Time.normalMode,
              title: Text('time_enabled'.tr),
              children: <Widget>[
                ListTile(
                  title: Row(
                    mainAxisSize: MainAxisSize.max,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '1'.tr + ': ',
                        style: Styles.instance.getNormalFont(),
                      ),
                      Expanded(
                        child:
                            relay1Time.relay1TimeEntity.time1!.days.isNotEmpty
                                ? Text(
                                    relay1Time.relay1TimeEntity.time1!
                                        .convertMyTimeToString(),
                                    style: Styles.instance.getNormalFont(),
                                  )
                                : Text('no_time_selected'.tr,
                                    style: Styles.instance.getNormalFont()),
                      ),
                      IconButton(
                        icon: const Icon(Icons.alarm),
                        tooltip: 'select_time'.tr,
                        onPressed: () async {
                          MyTime myTime =
                              await Get.bottomSheet(TimeSelectBottomSheet(
                            controller: controller,
                            myTime: relay1Time.relay1TimeEntity.time1 ??
                                MyTime(days: []),
                          ));
                          relay1Time.relay1TimeEntity.time1 = myTime;
                        },
                      ),
                      IconButton(
                        onPressed: () {
                          relay1Time.relay1TimeEntity.time1 = MyTime(days: []);
                          controller.update();
                        },
                        icon: const Icon(Icons.delete),
                        tooltip: 'delete_time'.tr,
                      )
                    ],
                  ),
                ),
              ],
            ),
          ),
          Visibility(
            visible: !relay1Time.normalMode,
            child: Row(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                    child: Text(
                  'not_time_in_siren_mode'.tr,
                  style: Styles.instance
                      .getNormalFont()
                      .copyWith(color: Get.theme.primaryColor),
                ))
              ],
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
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
                              .set1TimeRelayOnBoard(
                                  relay1TimeWithDevice: relay1Time);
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
                              'app_does_not_allow_to_send_sms'.tr);
                        }
                      }
                    } else {
                      String result = await SMSFunctions.instance
                          .set1TimeRelayOnBoard(
                              relay1TimeWithDevice: relay1Time);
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
                  },
                  icon: Icon(Icons.send, color: Get.theme.primaryColor))
            ],
          )
        ],
      ),
    );
    Widget? leftCorner =
        CommonFunctions.getLeftCorner(relay1Time.gsmControllerBoard);
    Widget? rightCorner =
        CommonFunctions.getRightCorner(relay1Time.wifiControllerBoard);
    return MyTurkeyshCard(
      cornerLeftWidget: leftCorner,
      cornerRightWidget: rightCorner,
      isSlidable: isSlidable,
      actionPane: ActionPane(
        // A motion is a widget used to control how the pane animates.
        motion: const ScrollMotion(),
        extentRatio: 0.8,
        closeThreshold: 0.4,
        dragDismissible: true,
        openThreshold: .2,
        // A pane can dismiss the widget.
        //dismissible: DismissiblePane(onDismissed: () {}),
        // All actions are defined in the children parameter.
        children: [
          // A WidgetAction can have an icon and/or a label.
          SlidableAction(
            onPressed: (context) {
              showConfirmDialogCustom(context,
                  cancelable: false,
                  positiveText: 'edit'.tr,
                  negativeText: 'cancel'.tr,
                  onAccept: (context) {
                    Navigator.pop(context);
                    Get.toNamed(RouteHelper.getDeviceInputRoute(),
                        arguments: {"id": relay1Time.device!.id.toString()});
                  },
                  title: 'edit_confirmation_question_text'.tr,
                  dialogType: DialogType.UPDATE,
                  onCancel: (context) {
                    Navigator.pop(context);
                  });
            },
            backgroundColor: Get.theme.primaryColor.withOpacity(.8),
            foregroundColor: Colors.white,
            icon: Icons.edit,
            label: 'edit_device'.tr,
          ),
          SlidableAction(
            onPressed: (context) {
              showConfirmDialogCustom(context,
                  positiveText: 'delete'.tr,
                  negativeText: 'cancel'.tr, onAccept: (context) async {
                bool result = await DatabaseHelper.instance
                    .deleteDeviceById(relay1Time.device!.id!);
                if (result) {
                  controller.getData();
                  showCustomSnackBar('delete_device_success'.tr,
                      isError: !result);
                } else {
                  showCustomSnackBar('delete_device_failed'.tr,
                      isError: !result);
                }
              },
                  title: 'delete_confirmation_question_text'.tr,
                  dialogType: DialogType.DELETE);
            },
            backgroundColor: Get.theme.primaryColor.withOpacity(.6),
            foregroundColor: Colors.white,
            icon: Icons.delete,
            label: 'delete_device'.tr,
          ),
        ],
      ),
      imageRight: -100,
      imageLeft: -100,
      imageWidth: 300,
      imageHeight: 300,
      myWidget: child,
    );
  }
}
