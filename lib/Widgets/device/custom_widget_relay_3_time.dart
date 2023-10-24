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
import 'package:turkeysh_smart_home/Widgets/custom_widget_on_off.dart';
import 'package:turkeysh_smart_home/Widgets/device/time_select_bottom_sheet.dart';
import 'package:turkeysh_smart_home/Widgets/my_turkeysh_card.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/my_time.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/relay_3_time_with_device.dart';
import '../../Views/base/custom_snackbar.dart';

// ignore: must_be_immutable
class Relay3TimeWidget extends StatelessWidget {
  late Relay3TimeWithDevice relay3time;
  late ValueChanged<bool?> onChangeTime1Chk;
  late ValueChanged<bool?> onChangeTime2Chk;
  DeviceListController controller;
  bool isSlidable;

  Relay3TimeWidget(
      {required this.relay3time,
      required this.onChangeTime1Chk,
      required this.onChangeTime2Chk,
      required this.onChangeTime3Chk,
      required this.controller,
      this.isSlidable = true,
      Key? key})
      : super(key: key);
  late ValueChanged<bool?> onChangeTime3Chk;

  @override
  Widget build(BuildContext context) {
    Widget child = Padding(
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      child: ExpansionTile(
        iconColor: Get.theme.primaryColor,
        trailing: const Icon(Icons.settings),
        onExpansionChanged: (bool val) {
          debugPrint('expansion is :$val');
        },
        initiallyExpanded: false,
        title: ListTile(
          onTap: () async {
            bool res = await CommonFunctions.sendOnOffDevice(
                context: context,
                controller: controller,
                deviceKindId: relay3time.device!.deviceKindId,
                deviceKindIdId: relay3time.device!.deviceKindIdId!,
                boardId: relay3time.relay3timeEntity.boardId,
                nodeUniqueId: relay3time.relay3timeEntity.uniqueId!,
                val: !(relay3time.relay3timeEntity.isOn ?? false));
            if (res) {
              relay3time.relay3timeEntity.isOn =
                  !relay3time.relay3timeEntity.isOn!;
            }
            controller.update();
          },
          title: Text(relay3time.device!.deviceName,
              style: Styles.instance.getHeaderFont()),
          trailing: CustomWidgetOnOff(
              onChangeOnOff: (val) async {
                bool res = await CommonFunctions.sendOnOffDevice(
                    context: context,
                    controller: controller,
                    deviceKindId: relay3time.device!.deviceKindId,
                    deviceKindIdId: relay3time.device!.deviceKindIdId!,
                    boardId: relay3time.relay3timeEntity.boardId,
                    nodeUniqueId: relay3time.relay3timeEntity.uniqueId!,
                    val: val);
                if (res) {
                  relay3time.relay3timeEntity.isOn =
                      !relay3time.relay3timeEntity.isOn!;
                }
                controller.update();
              },
              onOffInput: relay3time.relay3timeEntity.isOn!),
        ),
        children: <Widget>[
          IgnorePointer(
            ignoring: !relay3time.modeNormal,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  title: Row(
                    mainAxisSize: MainAxisSize.max,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${'1'.tr}: ',
                        style: Styles.instance.getNormalFont(),
                      ),
                      Expanded(
                        child:
                            relay3time.relay3timeEntity.time1!.days.isNotEmpty
                                ? Text(
                                    relay3time.relay3timeEntity.time1!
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
                            myTime: relay3time.relay3timeEntity.time1 ??
                                MyTime(days: []),
                          ));
                          relay3time.relay3timeEntity.time1 = myTime;
                        },
                      ),
                      IconButton(
                        onPressed: () {
                          relay3time.relay3timeEntity.time1 = MyTime(days: []);
                          controller.update();
                        },
                        icon: const Icon(Icons.delete),
                        tooltip: 'delete_time'.tr,
                      )
                    ],
                  ),
                ),
                ListTile(
                  title: Row(
                    mainAxisSize: MainAxisSize.max,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${'2'.tr}: ',
                        style: Styles.instance.getNormalFont(),
                      ),
                      Expanded(
                        child:
                            relay3time.relay3timeEntity.time2!.days.isNotEmpty
                                ? Text(
                                    relay3time.relay3timeEntity.time2!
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
                            myTime: relay3time.relay3timeEntity.time2 ??
                                MyTime(days: []),
                          ));
                          if (myTime != MyTime(days: [])) {
                            relay3time.relay3timeEntity.time2 = myTime;
                          }
                        },
                      ),
                      IconButton(
                        onPressed: () {
                          relay3time.relay3timeEntity.time2 = MyTime(days: []);
                          controller.update();
                        },
                        icon: const Icon(Icons.delete),
                        tooltip: 'delete_time'.tr,
                      )
                    ],
                  ),
                ),
                ListTile(
                  title: Row(
                    mainAxisSize: MainAxisSize.max,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${'3'.tr}: ',
                        style: Styles.instance.getNormalFont(),
                      ),
                      Expanded(
                        child:
                            relay3time.relay3timeEntity.time3!.days.isNotEmpty
                                ? Text(
                                    relay3time.relay3timeEntity.time3!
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
                            myTime: relay3time.relay3timeEntity.time3 ??
                                MyTime(days: []),
                          ));
                          relay3time.relay3timeEntity.time3 = myTime;
                        },
                      ),
                      IconButton(
                        onPressed: () {
                          relay3time.relay3timeEntity.time3 = MyTime(days: []);
                          controller.update();
                        },
                        icon: const Icon(Icons.delete),
                        tooltip: 'delete_time'.tr,
                      )
                    ],
                  ),
                ),
                Visibility(
                  visible: !relay3time.modeNormal,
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
                          if (sendSMSPermissionStatus !=
                              PermissionStatus.granted) {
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
                                    .set3TimeRelayOnBoard(
                                        relay3timeWithDevice: relay3time);
                                if (result != '') {
                                  var check = await Get.toNamed(
                                      RouteHelper.getPinPutRoute(),
                                      arguments: {'pin_code': result});
                                  bool checkCode =
                                      (check == null) ? false : check;
                                  if (checkCode) {
                                    await SMSFunctions.instance
                                        .runQuery(result);
                                  }
                                }
                              } else {
                                showCustomSnackBar(
                                    'app_does_not_allow_to_send_sms'.tr);
                              }
                            }
                          } else {
                            String result = await SMSFunctions.instance
                                .set3TimeRelayOnBoard(
                                    relay3timeWithDevice: relay3time);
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
          )
        ],
      ),
    );
    Widget? leftCorner =
        CommonFunctions.getLeftCorner(relay3time.gsmController);
    Widget? rightCorner =
        CommonFunctions.getRightCorner(relay3time.wifiController);
    return MyTurkeyshCard(
      cornerLeftWidget: leftCorner,
      cornerRightWidget: rightCorner,
      imageHeight: 400,
      imageWidth: 400,
      imageLeft: -150,
      imageRight: -150,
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
                        arguments: {"id": relay3time.device!.id.toString()});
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
                    .deleteDeviceById(relay3time.device!.id!);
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
      myWidget: child,
    );
  }
}
