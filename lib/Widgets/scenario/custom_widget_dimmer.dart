import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_sliders/sliders.dart';
import 'package:turkeysh_smart_home/Controllers/scenario_input_controller.dart';
import 'package:turkeysh_smart_home/Utils/dimensions.dart';
import 'package:turkeysh_smart_home/Widgets/custom_widget_on_off.dart';
import 'package:turkeysh_smart_home/Widgets/my_turkeysh_card.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/dimmer_with_device.dart';

// ignore: must_be_immutable
class DimmerWidget extends StatelessWidget {
  late DimmerWithDevice dimmer;
  bool isSlidable;
  ScenarioInputController controller;

  DimmerWidget(
      {Key? key,
      required this.dimmer,
      this.isSlidable = true,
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
              dimmer.dimmerEntity.isOn = !dimmer.dimmerEntity.isOn!;
              controller.update();
            },
            title: Text(dimmer.device!.deviceName),
            trailing: CustomWidgetOnOff(
                onOffInput: dimmer.dimmerEntity.isOn!,
                onChangeOnOff: (val) {
                  dimmer.dimmerEntity.isOn = !dimmer.dimmerEntity.isOn!;
                  controller.update();
                }),
          ),
          SfSlider(
            min: 0,
            max: 100,
            value: dimmer.dimmerEntity.value,
            interval: 1,
            showTicks: true,
            showLabels: true,
            enableTooltip: true,
            minorTicksPerInterval: 1,
            onChanged: (value) {
              dimmer.dimmerEntity.value = value;
            },
          ),
        ],
      ),
    );
    return MyTurkeyshCard(
      myWidget: child,
      imageRight: -100,
      imageLeft: -100,
      imageWidth: 300,
      imageHeight: 300,
    );
  }
}
