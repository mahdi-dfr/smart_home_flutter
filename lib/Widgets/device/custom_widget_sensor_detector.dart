import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:syncfusion_flutter_gauges/gauges.dart';
import 'package:turkeysh_smart_home/Controllers/device_list_controller.dart';
import 'package:turkeysh_smart_home/Helpers/database_helper.dart';
import 'package:turkeysh_smart_home/Helpers/route_helper.dart';
import 'package:turkeysh_smart_home/Utils/common_functions.dart';
import 'package:turkeysh_smart_home/Utils/dimensions.dart';
import 'package:turkeysh_smart_home/Utils/styles.dart';
import 'package:turkeysh_smart_home/Views/base/custom_snackbar.dart';
import 'package:turkeysh_smart_home/Widgets/my_turkeysh_card.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/sensor_detector_with_device.dart';

// ignore: must_be_immutable
class SensorDetectorWidget extends StatelessWidget {
  late SensorDetectorWithDevice sensorDetector;
  DeviceListController controller;
  bool isSlidable;

  SensorDetectorWidget(
      {Key? key,
      this.isSlidable = true,
      required this.sensorDetector,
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
            title: Text(
              sensorDetector.device!.deviceName,
              style: Styles.instance.getHeaderFont(),
            ),
            /*trailing: CustomWidgetOnOff(
                onChangeOnOff: (val) {
                  tempDetector.sensorDetectionEntity.isOn =
                      !tempDetector.sensorDetectionEntity.isOn!;
                  controller.update();
                },
                onOffInput: tempDetector.sensorDetectionEntity.isOn!),*/
          ),
          Text(
              '${sensorDetector.sensorDetectionEntity.value} ${sensorDetector.sensorTypeModel.unit!.tr}',
              style: Styles.instance.getHeaderFont()),
          SfRadialGauge(
              title: GaugeTitle(
                  text: sensorDetector.sensorTypeModel.name!.tr,
                  textStyle: Styles.instance
                      .getHeaderFont()
                      .copyWith(fontSize: 20.0, fontWeight: FontWeight.bold)),
              axes: <RadialAxis>[
                RadialAxis(
                    axisLabelStyle: GaugeTextStyle(
                        color: Get.theme.textTheme.bodyText1!.color!,
                        fontFamily: 'IranSans'),
                    tickOffset: 30,
                    labelOffset: 30,
                    showAxisLine: false,
                    useRangeColorForAxis: true,
                    minimum: sensorDetector.sensorTypeModel.min!.toDouble(),
                    maximum: sensorDetector.sensorTypeModel.max!.toDouble(),
                    ranges: <GaugeRange>[
                      GaugeRange(
                          startValue: 0,
                          endValue: sensorDetector.sensorTypeModel.max! / 3,
                          color: Colors.green,
                          startWidth: 0,
                          endWidth: 10),
                      GaugeRange(
                          startValue: sensorDetector.sensorTypeModel.max! / 3,
                          endValue: sensorDetector.sensorTypeModel.max! * 2 / 3,
                          color: Colors.orange,
                          startWidth: 10,
                          endWidth: 20),
                      GaugeRange(
                          startValue:
                              sensorDetector.sensorTypeModel.max! * 2 / 3,
                          endValue:
                              sensorDetector.sensorTypeModel.max!.toDouble(),
                          color: Colors.red,
                          startWidth: 20,
                          endWidth: 30)
                    ],
                    pointers: <GaugePointer>[
                      NeedlePointer(
                          value: sensorDetector.sensorDetectionEntity.value!
                              .toDouble())
                    ],
                    annotations: <GaugeAnnotation>[
                      GaugeAnnotation(
                          widget: Text(
                              sensorDetector.sensorDetectionEntity.value!
                                  .toString(),
                              style: Styles.instance.getHeaderFont().copyWith(
                                  fontSize: 25, fontWeight: FontWeight.bold)),
                          angle: 90,
                          positionFactor: 0.5)
                    ])
              ])
        ],
      ),
    );
    Widget? leftCorner =
        CommonFunctions.getLeftCorner(sensorDetector.gsmControllerBoard);
    Widget? rightCorner =
        CommonFunctions.getRightCorner(sensorDetector.wifiControllerBoard);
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
                      "id": sensorDetector.device!.id.toString()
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
                  negativeText: 'cancel'.tr, onAccept: (context) async {
                bool result = await DatabaseHelper.instance
                    .deleteDeviceById(sensorDetector.device!.id!);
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
