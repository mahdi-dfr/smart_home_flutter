import 'package:flutter/material.dart';
import 'package:turkeysh_smart_home/Controllers/scenario_input_controller.dart';
import 'package:turkeysh_smart_home/Utils/dimensions.dart';
import 'package:turkeysh_smart_home/Widgets/custom_widget_on_off.dart';
import 'package:turkeysh_smart_home/Widgets/my_turkeysh_card.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/motion_detector_with_device.dart';
// ignore: must_be_immutable
class MotionDetectorWidget extends StatelessWidget {
  late MotionDetectorWithDevice motionDetector;
  bool isSlidable;
  ScenarioInputController controller;
  MotionDetectorWidget(
      {Key? key,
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
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            onTap: () {
              motionDetector.motionDetectorEntity.isOn =
              !motionDetector.motionDetectorEntity.isOn!;
              controller.update();
            },
            title: Text(motionDetector.device!.deviceName),
            trailing: CustomWidgetOnOff(
                onChangeOnOff: (val) {
                  motionDetector.motionDetectorEntity.isOn =
                  !motionDetector.motionDetectorEntity.isOn!;
                  controller.update();
                },
                onOffInput: motionDetector.motionDetectorEntity.isOn!),
          ),
        ],
      ),
    );
    return MyTurkeyshCard(
      imageRight: -100,
      imageLeft: -100,
      imageWidth: 300,
      imageHeight: 300,
      myWidget: child,
    );
  }}