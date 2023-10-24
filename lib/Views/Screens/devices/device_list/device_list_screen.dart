import 'package:flutter/material.dart';
import 'package:flutter_sticky_header/flutter_sticky_header.dart';
import 'package:get/get.dart';
import 'package:turkeysh_smart_home/Controllers/device_list_controller.dart';
import 'package:turkeysh_smart_home/Helpers/route_helper.dart';
import 'package:turkeysh_smart_home/Utils/app_tables_names.dart';
import 'package:turkeysh_smart_home/Utils/dimensions.dart';
import 'package:turkeysh_smart_home/Utils/styles.dart';
import 'package:turkeysh_smart_home/Widgets/custom_app_bar_delegate.dart';
import 'package:turkeysh_smart_home/Widgets/device/custom_widget_dimmer.dart';
import 'package:turkeysh_smart_home/Widgets/device/custom_widget_motion_detector.dart';
import 'package:turkeysh_smart_home/Widgets/device/custom_widget_relay_1_time.dart';
import 'package:turkeysh_smart_home/Widgets/device/custom_widget_relay_3_time.dart';
import 'package:turkeysh_smart_home/Widgets/device/custom_widget_sensor_detector.dart';
import 'package:turkeysh_smart_home/Widgets/header_sticky.dart';
import 'package:turkeysh_smart_home/Widgets/lottie_empty.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/room_with_detail_device_kind.dart';

class DeviceListScreen extends StatelessWidget {
  const DeviceListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    DeviceListController deviceListController =
        Get.find<DeviceListController>();
    deviceListController.init();
    return SafeArea(
      top: false,
      bottom: true,
      child: GetBuilder<DeviceListController>(
        init: DeviceListController(),
        builder: (c) {
          return Scaffold(
              backgroundColor: Get.theme.scaffoldBackgroundColor,
              body: c.loading
                  ? Container(
                      color: Get.theme.scaffoldBackgroundColor,
                    )
                  : CustomScrollView(
                      scrollDirection: Axis.vertical,
                      slivers: [
                        SliverPersistentHeader(
                            pinned: true,
                            delegate: SliverCustomAppBar(
                                backgroundColor:
                                    Get.theme.scaffoldBackgroundColor,
                                maxHeight: c.typeList == 'room'
                                    ? Dimensions.defaultAppbarHeightLarge
                                    : Dimensions.defaultAppbarHeightSmall,
                                minHeight: Dimensions.defaultAppbarHeightSmall,
                                imageAssetSrc: c.typeList == 'room'
                                    ? c.roomsWithFullDetailsDeviceKind[0].room!
                                        .roomImage
                                    : null,
                                titleWidget: Text(
                                  c.typeList == 'room'
                                      ? c.roomsWithFullDetailsDeviceKind[0]
                                          .room!.roomName
                                      : c.header,
                                  style: Styles.instance.getHeaderFont(),
                                ))),
                        SliverVisibility(
                          visible: c.checkIsEmpty(),
                          sliver: SliverToBoxAdapter(
                            child: SizedBox(
                              width: Get.width / 2,
                              height: Get.height / 3,
                              child: const LottieEmpty(),
                            ).paddingOnly(top: 100),
                          ),
                        ),
                        ...getSlivers(
                            c, c.roomsWithFullDetailsDeviceKind, c.typeList,
                            deviceKindId: c.deviceKindId),
                        /*c.typeList == 'room'
                            ? SliverFillRemaining(
                                hasScrollBody: false,
                                child: Container(
                                  color: Get.theme.backgroundColor,
                                  child: Padding(
                                    padding: const EdgeInsets.all(20.0),
                                    child: Image.asset(Images.logo, height: 50),
                                  ),
                                ),
                              )
                            : const SliverFillRemaining(
                                hasScrollBody: false,
                                child: SizedBox(
                                  height: 0,
                                ),
                              ),*/
                      ],
                    ),
              //Init Floating Action Bubble
              floatingActionButton: FloatingActionButton(
                child: const Icon(Icons.add),
                onPressed: () {
                  if (deviceListController.typeList == 'room') {
                    Get.toNamed(RouteHelper.getDeviceInputRoute(), arguments: {
                      'id': '0',
                      'room_id': deviceListController.roomId.toString()
                    });
                  } else if (deviceListController.typeList == 'device_kind') {
                    Get.toNamed(RouteHelper.getDeviceInputRoute(), arguments: {
                      'id': '0',
                      'device_kind_id':
                          deviceListController.deviceKindId.toString()
                    });
                  }
                },
              )
              /*FloatingActionBubble(
                // Menu items
                items: <Bubble>[
                  // Floating action menu item
                  Bubble(
                    title: "add_device".tr,
                    iconColor: Colors.white,
                    bubbleColor: Get.theme.primaryColor,
                    icon: Icons.add,
                    titleStyle: Styles.instance
                        .getHeaderFont()
                        .copyWith(color: Colors.white),
                    onPress: () {
                      c.animationController.reverse();
                      if (deviceListController.typeList == 'room') {
                        Get.toNamed(RouteHelper.getDeviceInputRoute(),
                            arguments: {
                              'id': '0',
                              'room_id': deviceListController.roomId.toString()
                            });
                      } else if (deviceListController.typeList ==
                          'device_kind') {
                        Get.toNamed(RouteHelper.getDeviceInputRoute(),
                            arguments: {
                              'id': '0',
                              'device_kind_id':
                                  deviceListController.deviceKindId.toString()
                            });
                      }
                    },
                  ),
                  // Floating action menu item
                  Bubble(
                    title: "send_changes".tr,
                    iconColor: Colors.white,
                    bubbleColor: Get.theme.primaryColor,
                    icon: Icons.send,
                    titleStyle: Styles.instance
                        .getHeaderFont()
                        .copyWith(color: Colors.white),
                    onPress: () {
                      c.animationController.reverse();
                      Get.bottomSheet(BottomSheetChanges(controller: c),
                          backgroundColor: Colors.transparent,
                          isScrollControlled: true);
                    },
                  ),
                ],
                // animation controller
                animation: c.animation,
                // On pressed change animation state
                onPress: () => c.animationController.isCompleted
                    ? c.animationController.reverse()
                    : c.animationController.forward(),
                // Floating Action button Icon color
                iconColor: Colors.white,
                // Floating Action button Icon
                animatedIconData: AnimatedIcons.menu_close,
                backGroundColor: Get.theme.primaryColor,
              ).marginOnly(bottom: Dimensions.paddingSizeDefault)*/
              );
        },
      ),
    );
  }

  List<SliverIgnorePointer> getSlivers(
      DeviceListController controller,
      List<RoomWithFullDetailsDeviceKind> roomsWithFullDetailsDeviceKind,
      typeList,
      {int deviceKindId = 0,
      bool ignorePointer = false}) {
    if (typeList == 'room') {
      return getSliversForRooms(controller, roomsWithFullDetailsDeviceKind,
          ignorePointer: ignorePointer);
    } else {
      return getSliversForDeviceKind(
          controller, roomsWithFullDetailsDeviceKind, deviceKindId,
          ignorePointer: ignorePointer);
    }
  }

  List<SliverIgnorePointer> getSliversForRooms(DeviceListController c,
      List<RoomWithFullDetailsDeviceKind> roomWithFullDetailsDeviceKind,
      {bool ignorePointer = false}) {
    List<SliverIgnorePointer> list = [];
    if (roomWithFullDetailsDeviceKind.first.relay3Times != null &&
        roomWithFullDetailsDeviceKind.first.relay3Times!.isNotEmpty) {
      list.add(SliverIgnorePointer(
        ignoring: ignorePointer,
        sliver: SliverStickyHeader(
          header: HeaderSticky(
            titleText: AppTableNames.relay3TimesTbl.tr,
          ),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, i) {
                DeviceListController c = Get.find<DeviceListController>();
                return Relay3TimeWidget(
                  controller: c,
                  relay3time:
                      roomWithFullDetailsDeviceKind.first.relay3Times![i],
                  onChangeTime1Chk: (bool? value) {},
                  onChangeTime2Chk: (bool? value) {},
                  onChangeTime3Chk: (bool? value) {},
                );
              },
              childCount:
                  roomWithFullDetailsDeviceKind.first.relay3Times!.length,
            ),
          ),
        ),
      ));
    }
    if (roomWithFullDetailsDeviceKind.first.relay1Times != null &&
        roomWithFullDetailsDeviceKind.first.relay1Times!.isNotEmpty) {
      list.add(SliverIgnorePointer(
        ignoring: ignorePointer,
        sliver: SliverStickyHeader(
          header: HeaderSticky(titleText: AppTableNames.relay1TimesTbl.tr),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, i) => Relay1TimeWidget(
                  controller: c,
                  relay1Time:
                      roomWithFullDetailsDeviceKind.first.relay1Times![i],
                  onChangeTime1Chk: (bool? value) {}),
              childCount:
                  roomWithFullDetailsDeviceKind.first.relay1Times!.length,
            ),
          ),
        ),
      ));
    }
    if (roomWithFullDetailsDeviceKind.first.motionDetectors != null &&
        roomWithFullDetailsDeviceKind.first.motionDetectors!.isNotEmpty) {
      list.add(SliverIgnorePointer(
        ignoring: ignorePointer,
        sliver: SliverStickyHeader(
          header: HeaderSticky(titleText: AppTableNames.motionDetectorTbl.tr),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, i) => MotionDetectorWidget(
                  controller: c,
                  motionDetector:
                      roomWithFullDetailsDeviceKind.first.motionDetectors![i]),
              childCount:
                  roomWithFullDetailsDeviceKind.first.motionDetectors!.length,
            ),
          ),
        ),
      ));
    }
    if (roomWithFullDetailsDeviceKind.first.dimmers != null &&
        roomWithFullDetailsDeviceKind.first.dimmers!.isNotEmpty) {
      list.add(SliverIgnorePointer(
        ignoring: ignorePointer,
        sliver: SliverStickyHeader(
          header: HeaderSticky(titleText: AppTableNames.dimmerTbl.tr),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, i) => DimmerWidget(
                  controller: c,
                  dimmer: roomWithFullDetailsDeviceKind.first.dimmers![i]),
              childCount: roomWithFullDetailsDeviceKind.first.dimmers!.length,
            ),
          ),
        ),
      ));
    }
    if (roomWithFullDetailsDeviceKind.first.tempDetects != null &&
        roomWithFullDetailsDeviceKind.first.tempDetects!.isNotEmpty) {
      list.add(SliverIgnorePointer(
        ignoring: ignorePointer,
        sliver: SliverStickyHeader(
          header: HeaderSticky(titleText: AppTableNames.tempDetectorTbl.tr),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, i) => SensorDetectorWidget(
                  controller: c,
                  sensorDetector:
                      roomWithFullDetailsDeviceKind.first.tempDetects![i]),
              childCount:
                  roomWithFullDetailsDeviceKind.first.tempDetects!.length,
            ),
          ),
        ),
      ));
    }
    if (roomWithFullDetailsDeviceKind.first.soilSensors != null &&
        roomWithFullDetailsDeviceKind.first.soilSensors!.isNotEmpty) {
      list.add(SliverIgnorePointer(
        ignoring: ignorePointer,
        sliver: SliverStickyHeader(
          header: HeaderSticky(titleText: AppTableNames.soilDetectionTbl.tr),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, i) => SensorDetectorWidget(
                  controller: c,
                  sensorDetector:
                      roomWithFullDetailsDeviceKind.first.soilSensors![i]),
              childCount:
                  roomWithFullDetailsDeviceKind.first.soilSensors!.length,
            ),
          ),
        ),
      ));
    }
    if (roomWithFullDetailsDeviceKind.first.gasSensors != null &&
        roomWithFullDetailsDeviceKind.first.gasSensors!.isNotEmpty) {
      list.add(SliverIgnorePointer(
        ignoring: ignorePointer,
        sliver: SliverStickyHeader(
          header: HeaderSticky(titleText: AppTableNames.gasDetectionTbl.tr),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, i) => SensorDetectorWidget(
                  controller: c,
                  sensorDetector:
                      roomWithFullDetailsDeviceKind.first.gasSensors![i]),
              childCount:
                  roomWithFullDetailsDeviceKind.first.gasSensors!.length,
            ),
          ),
        ),
      ));
    }
    if (roomWithFullDetailsDeviceKind.first.humidSensors != null &&
        roomWithFullDetailsDeviceKind.first.humidSensors!.isNotEmpty) {
      list.add(SliverIgnorePointer(
        ignoring: ignorePointer,
        sliver: SliverStickyHeader(
          header:
              HeaderSticky(titleText: AppTableNames.humidityDetectionTbl.tr),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, i) => SensorDetectorWidget(
                  controller: c,
                  sensorDetector:
                      roomWithFullDetailsDeviceKind.first.humidSensors![i]),
              childCount:
                  roomWithFullDetailsDeviceKind.first.humidSensors!.length,
            ),
          ),
        ),
      ));
    }
    return list;
  }

  List<SliverIgnorePointer> getSliversForDeviceKind(
      DeviceListController c,
      List<RoomWithFullDetailsDeviceKind> roomsWithFullDetailsDeviceKind,
      int deviceKindId,
      {bool ignorePointer = false}) {
    List<SliverIgnorePointer> list = [];
    for (var value in roomsWithFullDetailsDeviceKind) {
      if (value.relay3Times != null ||
          value.relay1Times != null ||
          value.motionDetectors != null ||
          value.dimmers != null ||
          value.soilSensors != null ||
          value.humidSensors != null ||
          value.gasSensors != null ||
          value.tempDetects != null) {
        list.add(SliverIgnorePointer(
          ignoring: ignorePointer,
          sliver: SliverStickyHeader(
            header: HeaderSticky(titleText: value.room!.roomName),
            sliver: (value.relay3Times != null && value.relay3Times!.isNotEmpty)
                ? SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, i) {
                        DeviceListController c =
                            Get.find<DeviceListController>();
                        return Relay3TimeWidget(
                          controller: c,
                          relay3time: value.relay3Times![i],
                          onChangeTime1Chk: (bool? value) {},
                          onChangeTime2Chk: (bool? value) {},
                          onChangeTime3Chk: (bool? value) {},
                        );
                      },
                      childCount: value.relay3Times!.length,
                    ),
                  )
                : (value.relay1Times != null && value.relay1Times!.isNotEmpty)
                    ? SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, i) => Relay1TimeWidget(
                              controller: c,
                              relay1Time: value.relay1Times![i],
                              onChangeTime1Chk: (bool? value) {}),
                          childCount: value.relay1Times!.length,
                        ),
                      )
                    : (value.motionDetectors != null &&
                            value.motionDetectors!.isNotEmpty)
                        ? SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, i) => MotionDetectorWidget(
                                  controller: c,
                                  motionDetector: value.motionDetectors![i]),
                              childCount: value.motionDetectors!.length,
                            ),
                          )
                        : (value.dimmers != null && value.dimmers!.isNotEmpty)
                            ? SliverList(
                                delegate: SliverChildBuilderDelegate(
                                  (context, i) => DimmerWidget(
                                      controller: c, dimmer: value.dimmers![i]),
                                  childCount: value.dimmers!.length,
                                ),
                              )
                            : (value.tempDetects != null &&
                                    value.tempDetects!.isNotEmpty)
                                ? SliverList(
                                    delegate: SliverChildBuilderDelegate(
                                      (context, i) => SensorDetectorWidget(
                                          controller: c,
                                          sensorDetector:
                                              value.tempDetects![i]),
                                      childCount: value.tempDetects!.length,
                                    ),
                                  )
                                : (value.gasSensors != null &&
                                        value.gasSensors!.isNotEmpty)
                                    ? SliverList(
                                        delegate: SliverChildBuilderDelegate(
                                          (context, i) => SensorDetectorWidget(
                                              controller: c,
                                              sensorDetector:
                                                  value.gasSensors![i]),
                                          childCount: value.gasSensors!.length,
                                        ),
                                      )
                                    : (value.humidSensors != null &&
                                            value.humidSensors!.isNotEmpty)
                                        ? SliverList(
                                            delegate:
                                                SliverChildBuilderDelegate(
                                              (context, i) =>
                                                  SensorDetectorWidget(
                                                      controller: c,
                                                      sensorDetector: value
                                                          .humidSensors![i]),
                                              childCount:
                                                  value.humidSensors!.length,
                                            ),
                                          )
                                        : (value.soilSensors != null &&
                                                value.soilSensors!.isNotEmpty)
                                            ? SliverList(
                                                delegate:
                                                    SliverChildBuilderDelegate(
                                                  (context, i) =>
                                                      SensorDetectorWidget(
                                                          controller: c,
                                                          sensorDetector: value
                                                              .soilSensors![i]),
                                                  childCount:
                                                      value.soilSensors!.length,
                                                ),
                                              )
                                            : SliverFillRemaining(
                                                hasScrollBody: false,
                                                child: Container(
                                                  color: Colors.orange[300],
                                                  child: const Padding(
                                                    padding:
                                                        EdgeInsets.all(20.0),
                                                    child:
                                                        FlutterLogo(size: 30),
                                                  ),
                                                ),
                                              ),
          ),
        ));
      }
    }
    return list;
  }
}
