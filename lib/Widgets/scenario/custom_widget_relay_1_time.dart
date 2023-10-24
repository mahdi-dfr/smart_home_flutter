import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:turkeysh_smart_home/Controllers/scenario_input_controller.dart';
import 'package:turkeysh_smart_home/Utils/dimensions.dart';
import 'package:turkeysh_smart_home/Utils/styles.dart';
import 'package:turkeysh_smart_home/Widgets/custom_widget_on_off.dart';
import 'package:turkeysh_smart_home/Widgets/my_turkeysh_card.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/my_time.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/relay_1_time_with_device.dart';

// ignore: must_be_immutable
class Relay1TimeWidget extends StatelessWidget {
  late Relay1TimeWithDevice relay1Time;
  late ValueChanged<bool?> onChangeTime1Chk;
  bool isTime;
  ScenarioInputController controller;

  Relay1TimeWidget(
      {Key? key,
      required this.relay1Time,
      required this.isTime,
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
            onTap: () {
              relay1Time.relay1TimeEntity.isOn =
                  !relay1Time.relay1TimeEntity.isOn!;
              controller.update();
            },
            title: Text(relay1Time.device!.deviceName),
            trailing: CustomWidgetOnOff(
                onChangeOnOff: (val) {
                  relay1Time.relay1TimeEntity.isOn =
                      !relay1Time.relay1TimeEntity.isOn!;
                  controller.update();
                },
                onOffInput: relay1Time.relay1TimeEntity.isOn!),
          ),
          isTime
              ? ExpansionTile(
                  initiallyExpanded: true,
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
                            child: relay1Time
                                    .relay1TimeEntity.time1!.days.isNotEmpty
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
                              //info in scenario don't set Time
                            },
                          ),
                          IconButton(
                            onPressed: () {
                              relay1Time.relay1TimeEntity.time1 =
                                  MyTime(days: []);
                              controller.update();
                            },
                            icon: const Icon(Icons.delete),
                            tooltip: 'delete_time'.tr,
                          )
                        ],
                      ),
                    ),
                  ],
                )
              : const SizedBox()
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
  }
}
