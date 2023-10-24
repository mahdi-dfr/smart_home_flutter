import 'package:fab_circular_menu/fab_circular_menu.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:telephony/telephony.dart';
import 'package:turkeysh_smart_home/Helpers/database_helper.dart';
import 'package:turkeysh_smart_home/Helpers/room_helper_repo.dart';
import 'package:turkeysh_smart_home/Helpers/route_helper.dart';
import 'package:turkeysh_smart_home/Utils/sms_functions.dart';
import 'package:turkeysh_smart_home/Views/base/custom_snackbar.dart';
import 'package:turkeysh_smart_home/data/model/db_models/device_entity.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/dimmer_with_device.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/motion_detector_with_device.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/relay_1_time_with_device.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/room_with_detail_device_kind.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/sensor_detector_with_device.dart';
import '../data/model/widget_models/relay_3_time_with_device.dart';

class DeviceListController extends GetxController
    with GetSingleTickerProviderStateMixin {
  //late Animation<double> animation;
  //late AnimationController animationController;
  late List<RoomWithFullDetailsDeviceKind> roomsWithFullDetailsDeviceKind;
  List<RoomWithFullDetailsDeviceKind> roomsWithFullDetailsDeviceKindOriginal =
      [];
  List<RoomWithFullDetailsDeviceKind> changes = [];
  int roomId = 0;
  bool loading = true;
  String header = '';
  int deviceKindId = 0;
  String typeList = 'room';
  final GlobalKey<FabCircularMenuState> fabKey = GlobalKey();

  @override
  void onInit() {
    typeList = Get.arguments['type_list'] ?? '';
    roomId = int.parse(Get.arguments['room_id'] ?? '0');
    deviceKindId = int.parse(Get.arguments['device_kind_id'] ?? '0');
    /*animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
    final curvedAnimation =
        CurvedAnimation(curve: Curves.easeInOut, parent: animationController);
    animation = Tween<double>(begin: 0, end: 1).animate(curvedAnimation);*/
    getDataInitial();
    super.onInit();
  }

  void init() {
    getData();
  }

  void getData() {
    loading = true;
    if (typeList == 'room') {
      RoomHelperRepo.instance
          .getRoomsWithFullDetailsDeviceKindDevices(roomId: roomId)
          .then((value) async {
        roomsWithFullDetailsDeviceKind = value ?? [];
        header = roomsWithFullDetailsDeviceKind.first.room!.roomName;
        String valueDir = (await getApplicationDocumentsDirectory()).path;
        String path = '$valueDir/rooms';
        roomsWithFullDetailsDeviceKind.first.room!.roomImage =
            '$path/${roomsWithFullDetailsDeviceKind.first.room!.roomImage!}';
        loading = false;
        update();
      });
    } else if (typeList == 'device_kind') {
      RoomHelperRepo.instance
          .getRoomsWithFullDetailsDeviceKindDevices(deviceKindId: deviceKindId)
          .then((value) async {
        roomsWithFullDetailsDeviceKind = value ?? [];
        header =
            (await DatabaseHelper.instance.getTableDeviceKind(deviceKindId)).tr;
        loading = false;
        update();
      });
    }
  }

  bool checkIsEmpty() {
    bool result = true;
    if (roomsWithFullDetailsDeviceKind.isEmpty) {
      result = true;
    } else {
      for (var i in roomsWithFullDetailsDeviceKind) {
        if (i.dimmers == null &&
            i.relay3Times == null &&
            i.relay1Times == null &&
            i.gasSensors == null &&
            i.soilSensors == null &&
            i.humidSensors == null &&
            i.tempDetects == null &&
            i.motionDetectors == null) {
          result = result && true;
        } else {
          result = result && false;
        }
      }
    }
    return result;
  }

  void getDataInitial() {
    loading = true;
    if (typeList == 'room') {
      RoomHelperRepo.instance
          .getRoomsWithFullDetailsDeviceKindDevices(roomId: roomId)
          .then((value) {
        roomsWithFullDetailsDeviceKindOriginal = value ?? [];
      });
    } else if (typeList == 'device_kind') {
      RoomHelperRepo.instance
          .getRoomsWithFullDetailsDeviceKindDevices(deviceKindId: deviceKindId)
          .then((value) async {
        roomsWithFullDetailsDeviceKindOriginal = value ?? [];
      });
    }
  }

  Future<DeviceModelEntity?> getDeviceById(int deviceKindId) async {
    return await DatabaseHelper.instance.getDeviceById(deviceKindId);
  }

  Future<bool> deleteDeviceById(int? id) async {
    bool result = await DatabaseHelper.instance.deleteDeviceById(id!);
    getData();
    return result;
  }

  List<RoomWithFullDetailsDeviceKind> createChangeList(
      {required List<RoomWithFullDetailsDeviceKind> data,
      required List<RoomWithFullDetailsDeviceKind> originalData}) {
    changes = [];
    for (int i = 0; i < originalData.length; i++) {
      changes.add(RoomWithFullDetailsDeviceKind(room: originalData[i].room));
      if (originalData[i].relay3Times != null) {
        for (int j = 0; j < originalData[i].relay3Times!.length; j++) {
          if (!checkEqualityRelay3Times(
              originalData: originalData[i].relay3Times![j],
              data: data[i].relay3Times![j])) {
            if (changes[i].relay3Times == null) {
              changes[i].relay3Times = [];
            }
            changes[i].relay3Times!.add(data[i].relay3Times![j]);
          } else {
            //Todo anything
          }
        }
      }
      if (originalData[i].relay1Times != null) {
        for (int j = 0; j < originalData[i].relay1Times!.length; j++) {
          if (!checkEqualityRelay1Times(
              originalData: originalData[i].relay1Times![j],
              data: data[i].relay1Times![j])) {
            if (changes[i].relay1Times == null) {
              changes[i].relay1Times = [];
            }
            changes[i].relay1Times!.add(data[i].relay1Times![j]);
          } else {
            //Todo anything
          }
        }
      }
      if (originalData[i].motionDetectors != null) {
        for (int j = 0; j < originalData[i].motionDetectors!.length; j++) {
          if (!checkEqualityMotionDetectors(
              originalData: originalData[i].motionDetectors![j],
              data: data[i].motionDetectors![j])) {
            if (changes[i].motionDetectors == null) {
              changes[i].motionDetectors = [];
            }
            changes[i].motionDetectors!.add(data[i].motionDetectors![j]);
          } else {
            //Todo anything
          }
        }
      }
      if (originalData[i].tempDetects != null) {
        for (int j = 0; j < originalData[i].tempDetects!.length; j++) {
          if (!checkEqualitySensorDetectors(
              originalData: originalData[i].tempDetects![j],
              data: data[i].tempDetects![j])) {
            if (changes[i].tempDetects == null) {
              changes[i].tempDetects = [];
            }
            changes[i].tempDetects!.add(data[i].tempDetects![j]);
          } else {
            //Todo anything
          }
        }
      }
      if (originalData[i].gasSensors != null) {
        for (int j = 0; j < originalData[i].gasSensors!.length; j++) {
          if (!checkEqualitySensorDetectors(
              originalData: originalData[i].gasSensors![j],
              data: data[i].gasSensors![j])) {
            if (changes[i].gasSensors == null) {
              changes[i].gasSensors = [];
            }
            changes[i].gasSensors!.add(data[i].gasSensors![j]);
          } else {
            //Todo anything
          }
        }
      }
      if (originalData[i].humidSensors != null) {
        for (int j = 0; j < originalData[i].humidSensors!.length; j++) {
          if (!checkEqualitySensorDetectors(
              originalData: originalData[i].humidSensors![j],
              data: data[i].humidSensors![j])) {
            if (changes[i].humidSensors == null) {
              changes[i].humidSensors = [];
            }
            changes[i].humidSensors!.add(data[i].humidSensors![j]);
          } else {
            //Todo anything
          }
        }
      }
      if (originalData[i].soilSensors != null) {
        for (int j = 0; j < originalData[i].soilSensors!.length; j++) {
          if (!checkEqualitySensorDetectors(
              originalData: originalData[i].soilSensors![j],
              data: data[i].soilSensors![j])) {
            if (changes[i].soilSensors == null) {
              changes[i].soilSensors = [];
            }
            changes[i].soilSensors!.add(data[i].soilSensors![j]);
          } else {
            //Todo anything
          }
        }
      }
      if (originalData[i].dimmers != null) {
        for (int j = 0; j < originalData[i].dimmers!.length; j++) {
          if (!checkEqualityDimmers(
              originalData: originalData[i].dimmers![j],
              data: data[i].dimmers![j])) {
            if (changes[i].dimmers == null) {
              changes[i].dimmers = [];
            }
            changes[i].dimmers!.add(data[i].dimmers![j]);
          } else {
            //Todo anything
          }
        }
      }
    }
    return changes;
  }

  Future<bool> sendOnOff(
      {required int devTypeId,
      required int devTypeIdId,
      required int boardId,
      required int nodeUniqueId,
      required bool onOff}) async {
    final bool? result = await Telephony.instance.requestPhoneAndSmsPermissions;
    debugPrint('permission:$result');
    if (result != null && result) {
      String res = await SMSFunctions.instance.setActionToBoard(
          deviceKindId: devTypeId,
          devTypeIdId: devTypeIdId,
          boardId: boardId,
          nodeUniqueId: nodeUniqueId,
          onOff: onOff);
      if (res != '') {
        var check = await Get.toNamed(RouteHelper.getPinPutRoute(),
            arguments: {'pin_code': res});
        bool checkCode = (check == null) ? false : check;
        if (checkCode) {
          await SMSFunctions.instance.runQuery(res);
          return true;
        }
      }
    } else {
      showCustomSnackBar('app_does_not_allow_to_send_sms'.tr, isError: true);
      openAppSettings();
    }
    return false;
  }

  static bool checkEqualityMotionDetectors(
      {required MotionDetectorWithDevice data,
      required MotionDetectorWithDevice originalData}) {
    return data.motionDetectorEntity == originalData.motionDetectorEntity;
  }

  static bool checkEqualityDimmers(
      {required DimmerWithDevice data,
      required DimmerWithDevice originalData}) {
    return data.dimmerEntity == originalData.dimmerEntity;
  }

  static bool checkEqualityRelay1Times(
      {required Relay1TimeWithDevice data,
      required Relay1TimeWithDevice originalData}) {
    return data.relay1TimeEntity == originalData.relay1TimeEntity;
  }

  static bool checkEqualityRelay3Times(
      {required Relay3TimeWithDevice data,
      required Relay3TimeWithDevice originalData}) {
    return data.relay3timeEntity == originalData.relay3timeEntity;
  }

  static bool checkEqualitySensorDetectors(
      {required SensorDetectorWithDevice data,
      required SensorDetectorWithDevice originalData}) {
    return data.sensorDetectionEntity == originalData.sensorDetectionEntity;
  }
}
