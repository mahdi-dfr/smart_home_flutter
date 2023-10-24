import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:turkeysh_smart_home/Controllers/scenario_input_controller.dart';
import 'package:turkeysh_smart_home/Utils/dimensions.dart';
import 'package:turkeysh_smart_home/Utils/styles.dart';
import 'package:turkeysh_smart_home/Widgets/custom_widget_on_off.dart';
import 'package:turkeysh_smart_home/Widgets/my_turkeysh_card.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/my_time.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/relay_3_time_with_device.dart';

// ignore: must_be_immutable
class Relay3TimeWidget extends StatelessWidget {
  late Relay3TimeWithDevice relay3time;
  late ValueChanged<bool?> onChangeTime1Chk;
  late ValueChanged<bool?> onChangeTime2Chk;
  ScenarioInputController controller;
  bool hasTime;

  Relay3TimeWidget(
      {required this.relay3time,
      required this.onChangeTime1Chk,
      required this.hasTime,
      required this.onChangeTime2Chk,
      required this.onChangeTime3Chk,
      required this.controller,
      Key? key})
      : super(key: key);
  late ValueChanged<bool?> onChangeTime3Chk;

  @override
  Widget build(BuildContext context) {
    Widget child = Padding(
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            onTap: () {
              relay3time.relay3timeEntity.isOn =
                  !relay3time.relay3timeEntity.isOn!;
              controller.update();
            },
            title: Text(relay3time.device!.deviceName,
                style: Styles.instance.getHeaderFont()),
            trailing: CustomWidgetOnOff(
                onChangeOnOff: (val) {
                  relay3time.relay3timeEntity.isOn =
                      !relay3time.relay3timeEntity.isOn!;
                  controller.update();
                },
                onOffInput: relay3time.relay3timeEntity.isOn!),
          ),
          hasTime
              ? ExpansionTile(
                  initiallyExpanded: true,
                  title: Text(
                    'time_enabled'.tr,
                    style: Styles.instance.getHeaderFont(),
                  ),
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
                            child: relay3time
                                    .relay3timeEntity.time1!.days.isNotEmpty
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
                              //info in scenario don't set Time
                            },
                          ),
                          IconButton(
                            onPressed: () {
                              relay3time.relay3timeEntity.time1 =
                                  MyTime(days: []);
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
                            '2'.tr + ': ',
                            style: Styles.instance.getNormalFont(),
                          ),
                          Expanded(
                            child: relay3time
                                    .relay3timeEntity.time2!.days.isNotEmpty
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
                              //info in scenario don't set Time
                            },
                          ),
                          IconButton(
                            onPressed: () {
                              relay3time.relay3timeEntity.time2 =
                                  MyTime(days: []);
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
                            '3'.tr + ': ',
                            style: Styles.instance.getNormalFont(),
                          ),
                          Expanded(
                            child: relay3time
                                    .relay3timeEntity.time3!.days.isNotEmpty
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
                              //info in scenario don't set Time
                            },
                          ),
                          IconButton(
                            onPressed: () {
                              relay3time.relay3timeEntity.time3 =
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
      imageHeight: 400,
      imageWidth: 400,
      imageLeft: -150,
      imageRight: -150,
      myWidget: child,
    );
  }
}
