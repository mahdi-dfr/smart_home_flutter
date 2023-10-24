import 'package:flutter/material.dart';
import 'package:flutter_sticky_header/flutter_sticky_header.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:turkeysh_smart_home/Controllers/scenario_input_controller.dart';
import 'package:turkeysh_smart_home/Controllers/scenario_list_controller.dart';
import 'package:turkeysh_smart_home/Utils/app_tables_names.dart';
import 'package:turkeysh_smart_home/Utils/common_functions.dart';
import 'package:turkeysh_smart_home/Utils/dimensions.dart';
import 'package:turkeysh_smart_home/Utils/styles.dart';
import 'package:turkeysh_smart_home/Views/base/custom_snackbar.dart';
import 'package:turkeysh_smart_home/Widgets/custom_app_bar.dart';
import 'package:turkeysh_smart_home/Widgets/header_sticky.dart';
import 'package:turkeysh_smart_home/Widgets/scenario/custom_widget_dimmer.dart';
import 'package:turkeysh_smart_home/Widgets/scenario/custom_widget_motion_detector.dart';
import 'package:turkeysh_smart_home/Widgets/scenario/custom_widget_relay_1_time.dart';
import 'package:turkeysh_smart_home/Widgets/scenario/custom_widget_relay_3_time.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/room_with_detail_device_kind.dart';

class ScenarioInputScreen extends StatelessWidget {
  const ScenarioInputScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    ScenarioInputController scenarioInputCL =
        Get.find<ScenarioInputController>();
    scenarioInputCL.init();
    return SafeArea(
        child: Scaffold(
            appBar: CustomAppBar(
              height: Dimensions.defaultAppbarHeightSmall,
              titleWidget: Text(
                'scenario_input'.tr,
                style: Styles.instance.getHeaderFont(),
              ),
            ),
            body: GetBuilder<ScenarioInputController>(
              init: ScenarioInputController(),
              builder: (c) {
                return c.loading
                    ? const Center(child: CircularProgressIndicator())
                    : Column(
                        mainAxisSize: MainAxisSize.max,
                        children: [
                          CommonFunctions.myAppTextField(
                              (p0) => c.edited = true,
                              TextFieldType.NAME,
                              'scenario_name'.tr,
                              c.scenarioNameTC),
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                TabBar(
                                  tabs: c.tabs,
                                  controller: c.controller,
                                  indicatorColor: Get.theme.primaryColor,
                                  labelStyle: Styles.instance.getHeaderFont(),
                                  labelColor:
                                      Get.theme.textTheme.bodyText1!.color!,
                                ),
                                Expanded(
                                  child: TabBarView(
                                      controller: c.controller,
                                      children: c.tabs
                                          .asMap()
                                          .map((i, element) => MapEntry(
                                              i,
                                              CustomScrollView(
                                                scrollDirection: Axis.vertical,
                                                slivers: [
                                                  ...getSliversForRooms(
                                                      c: c,
                                                      roomWithFullDetailsDeviceKind:
                                                          c.roomsWithFullDetailsDeviceKind[
                                                              i]),
                                                ],
                                              )))
                                          .values
                                          .toList()),
                                ),
                              ],
                            ),
                          ),
                          AppButton(
                            color: Get.theme.primaryColor,
                            textStyle: Get.theme.textTheme.button,
                            // Optional
                            width: Get.width,
                            text: "submit".tr,
                            onTap: () {
                              if (scenarioInputCL.checkInputs()) {
                                scenarioInputCL
                                    .insertOrEditScenario()
                                    .then((value) {
                                  Get.back();
                                  showCustomSnackBar(
                                      value
                                          ? 'success_scenario_insert'.tr
                                          : 'failed_scenario_insert'.tr,
                                      isError: !value);
                                  ScenarioListController slc = Get.find();
                                  slc.getScenarios();
                                });
                              } else {
                                showCustomSnackBar(
                                    'required_field_necessary'.tr,
                                    isError: true);
                              }
                            },
                          ).paddingSymmetric(
                              horizontal: Dimensions.paddingSizeDefault,
                              vertical: Dimensions.paddingSizeDefault)
                        ],
                      );
              },
            )));
  }

  List<SliverIgnorePointer> getSliversForRooms(
      {required ScenarioInputController c,
      required RoomWithFullDetailsDeviceKind roomWithFullDetailsDeviceKind,
      bool ignorePointer = false}) {
    List<SliverIgnorePointer> list = [];
    if (roomWithFullDetailsDeviceKind.relay3Times != null &&
        roomWithFullDetailsDeviceKind.relay3Times!.isNotEmpty) {
      list.add(SliverIgnorePointer(
        ignoring: ignorePointer,
        sliver: SliverStickyHeader(
          header: HeaderSticky(
            titleText: AppTableNames.relay3TimesTbl.tr,
          ),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, i) {
                ScenarioInputController c = Get.find<ScenarioInputController>();
                return Relay3TimeWidget(
                  hasTime: false,
                  controller: c,
                  relay3time: roomWithFullDetailsDeviceKind.relay3Times![i],
                  onChangeTime1Chk: (bool? value) {},
                  onChangeTime2Chk: (bool? value) {},
                  onChangeTime3Chk: (bool? value) {},
                );
              },
              childCount: roomWithFullDetailsDeviceKind.relay3Times!.length,
            ),
          ),
        ),
      ));
    }
    if (roomWithFullDetailsDeviceKind.relay1Times != null &&
        roomWithFullDetailsDeviceKind.relay1Times!.isNotEmpty) {
      list.add(SliverIgnorePointer(
        ignoring: ignorePointer,
        sliver: SliverStickyHeader(
          header: HeaderSticky(titleText: AppTableNames.relay1TimesTbl.tr),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, i) => Relay1TimeWidget(
                  isTime: false,
                  controller: c,
                  relay1Time: roomWithFullDetailsDeviceKind.relay1Times![i],
                  onChangeTime1Chk: (bool? value) {}),
              childCount: roomWithFullDetailsDeviceKind.relay1Times!.length,
            ),
          ),
        ),
      ));
    }
    if (roomWithFullDetailsDeviceKind.motionDetectors != null &&
        roomWithFullDetailsDeviceKind.motionDetectors!.isNotEmpty) {
      list.add(SliverIgnorePointer(
        ignoring: ignorePointer,
        sliver: SliverStickyHeader(
          header: HeaderSticky(titleText: AppTableNames.motionDetectorTbl.tr),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, i) => MotionDetectorWidget(
                  controller: c,
                  motionDetector:
                      roomWithFullDetailsDeviceKind.motionDetectors![i]),
              childCount: roomWithFullDetailsDeviceKind.motionDetectors!.length,
            ),
          ),
        ),
      ));
    }
    if (roomWithFullDetailsDeviceKind.dimmers != null &&
        roomWithFullDetailsDeviceKind.dimmers!.isNotEmpty) {
      list.add(SliverIgnorePointer(
        ignoring: ignorePointer,
        sliver: SliverStickyHeader(
          header: HeaderSticky(titleText: AppTableNames.dimmerTbl.tr),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, i) => DimmerWidget(
                  controller: c,
                  dimmer: roomWithFullDetailsDeviceKind.dimmers![i]),
              childCount: roomWithFullDetailsDeviceKind.dimmers!.length,
            ),
          ),
        ),
      ));
    }
    return list;
  }
}
