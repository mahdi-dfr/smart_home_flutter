import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:syncfusion_flutter_sliders/sliders.dart';
import 'package:turkeysh_smart_home/Controllers/device_list_controller.dart';
import 'package:turkeysh_smart_home/Helpers/database_helper.dart';
import 'package:turkeysh_smart_home/Helpers/route_helper.dart';
import 'package:turkeysh_smart_home/Utils/common_functions.dart';
import 'package:turkeysh_smart_home/Utils/dimensions.dart';
import 'package:turkeysh_smart_home/Utils/sms_functions.dart';
import 'package:turkeysh_smart_home/Views/base/custom_snackbar.dart';
import 'package:turkeysh_smart_home/Widgets/custom_widget_on_off.dart';
import 'package:turkeysh_smart_home/Widgets/my_turkeysh_card.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/dimmer_with_device.dart';

// ignore: must_be_immutable
class DimmerWidget extends StatelessWidget {
  late DimmerWithDevice dimmer;
  bool isSlidable;
  DeviceListController controller;

  DimmerWidget(
      {Key? key,
      required this.dimmer,
      this.isSlidable = true,
      required this.controller})
      : super(key: key);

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
                deviceKindId: dimmer.device!.deviceKindId,
                deviceKindIdId: dimmer.device!.deviceKindIdId!,
                boardId: dimmer.dimmerEntity.boardId!,
                nodeUniqueId: dimmer.dimmerEntity.uniqueId!,
                val: !(dimmer.dimmerEntity.isOn!));
            if (res) {
              dimmer.dimmerEntity.isOn = !(dimmer.dimmerEntity.isOn!);
            }
            controller.update();
          },
          title: Text(dimmer.device!.deviceName),
          trailing: CustomWidgetOnOff(
              onOffInput: dimmer.dimmerEntity.isOn!,
              onChangeOnOff: (val) async {
                bool res = await CommonFunctions.sendOnOffDevice(
                    context: context,
                    controller: controller,
                    deviceKindId: dimmer.device!.deviceKindId,
                    deviceKindIdId: dimmer.device!.deviceKindIdId!,
                    boardId: dimmer.dimmerEntity.boardId!,
                    nodeUniqueId: dimmer.dimmerEntity.uniqueId!,
                    val: val);
                if (res) {
                  dimmer.dimmerEntity.isOn = !(dimmer.dimmerEntity.isOn!);
                }
                controller.update();
              }),
        ),
        children: <Widget>[
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SfSlider(
                min: 0,
                max: 99,
                value: dimmer.dimmerEntity.value,
                interval: 10,
                shouldAlwaysShowTooltip: true,
                showTicks: true,
                showLabels: true,
                enableTooltip: true,
                minorTicksPerInterval: 1,
                onChanged: (value) {
                  dimmer.dimmerEntity.value = value.round();
                  controller.update();
                },
              ).marginOnly(top: 40),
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
                                  .setOnOffDimmerPercent(
                                      dimmerWithDevice: dimmer);
                              if (result != '') {
                                var check = await Get.toNamed(
                                    RouteHelper.getPinPutRoute(),
                                    arguments: {'pin_code': result});
                                bool checkCode =
                                    (check == null) ? false : check;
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
                              .setOnOffDimmerPercent(dimmerWithDevice: dimmer);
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
          )
        ],
      ),
    );
    Widget? leftCorner =
        CommonFunctions.getLeftCorner(dimmer.gsmControllerBoard);
    Widget? rightCorner =
        CommonFunctions.getRightCorner(dimmer.wifiControllerBoard);
    return MyTurkeyshCard(
      cornerLeftWidget: leftCorner,
      cornerRightWidget: rightCorner,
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
                        arguments: {"id": dimmer.device!.id.toString()});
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
                    .deleteDeviceById(dimmer.device!.id!);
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
      isSlidable: isSlidable,
      myWidget: child,
      imageRight: -100,
      imageLeft: -100,
      imageWidth: 300,
      imageHeight: 300,
    );
  }
}
