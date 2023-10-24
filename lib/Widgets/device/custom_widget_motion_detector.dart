import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:turkeysh_smart_home/Controllers/device_list_controller.dart';
import 'package:turkeysh_smart_home/Helpers/database_helper.dart';
import 'package:turkeysh_smart_home/Helpers/route_helper.dart';
import 'package:turkeysh_smart_home/Utils/common_functions.dart';
import 'package:turkeysh_smart_home/Utils/dimensions.dart';
import 'package:turkeysh_smart_home/Utils/styles.dart';
import 'package:turkeysh_smart_home/Views/base/custom_snackbar.dart';
import 'package:turkeysh_smart_home/Widgets/custom_widget_on_off.dart';
import 'package:turkeysh_smart_home/Widgets/my_turkeysh_card.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/motion_detector_with_device.dart';

// ignore: must_be_immutable
class MotionDetectorWidget extends StatelessWidget {
  late MotionDetectorWithDevice motionDetector;
  bool isSlidable;
  DeviceListController controller;

  MotionDetectorWidget({Key? key,
    this.isSlidable = true,
    required this.motionDetector,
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
      child: IgnorePointer(
        ignoring: motionDetector.modeNormal,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              onTap: () async {
                bool res = await CommonFunctions.sendOnOffDevice(
                    context: context,
                    controller: controller,
                    deviceKindId: motionDetector.device!.deviceKindId,
                    deviceKindIdId: motionDetector.device!.deviceKindIdId!,
                    boardId: motionDetector.motionDetectorEntity.boardId!,
                    nodeUniqueId: motionDetector.motionDetectorEntity.uniqueId!,
                    val: !(motionDetector.motionDetectorEntity.isOn ?? false));
                if (res) {
                  motionDetector.motionDetectorEntity.isOn =
                  !(motionDetector.motionDetectorEntity.isOn!);
                }
                controller.update();
              },
              title: Text(motionDetector.device!.deviceName),
              trailing: CustomWidgetOnOff(
                  onChangeOnOff: (val) async {
                    bool res = await CommonFunctions.sendOnOffDevice(
                        context: context,
                        controller: controller,
                        deviceKindId: motionDetector.device!.deviceKindId,
                        deviceKindIdId: motionDetector.device!.deviceKindIdId!,
                        boardId: motionDetector.motionDetectorEntity.boardId!,
                        nodeUniqueId:
                        motionDetector.motionDetectorEntity.uniqueId!,
                        val: val);
                    if (res) {
                      motionDetector.motionDetectorEntity.isOn =
                      !(motionDetector.motionDetectorEntity.isOn!);
                    }
                    controller.update();
                  },
                  onOffInput: motionDetector.motionDetectorEntity.isOn!),
            ),
            Visibility(
              visible: motionDetector.modeNormal,
              child: Row(
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                      child: Text(
                        'no_motion_in_normal_mode'.tr,
                        style: Styles.instance
                            .getNormalFont()
                            .copyWith(color: Get.theme.primaryColor),
                      ))
                ],
              ),
            ),
          ],
        ),
      ),
    );
    Widget? leftCorner =
    CommonFunctions.getLeftCorner(motionDetector.gsmControllerBoard);
    Widget? rightCorner =
    CommonFunctions.getRightCorner(motionDetector.wifiControllerBoard);
    return MyTurkeyshCard(
      cornerLeftWidget: leftCorner,
      cornerRightWidget: rightCorner,
      imageRight: -100,
      imageLeft: -100,
      imageWidth: 300,
      imageHeight: 300,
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
                    Get.toNamed(RouteHelper.getDeviceInputRoute(), arguments: {
                      "id": motionDetector.device!.id.toString()
                    });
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
                  negativeText: 'cancel'.tr,
                  onAccept: (context) async {
                    bool result = await DatabaseHelper.instance
                        .deleteDeviceById(motionDetector.device!.id!);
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
    );
  }
}