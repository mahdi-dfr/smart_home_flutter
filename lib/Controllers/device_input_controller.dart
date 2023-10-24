import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:turkeysh_smart_home/Controllers/home_controller.dart';
import 'package:turkeysh_smart_home/Helpers/database_helper.dart';
import 'package:turkeysh_smart_home/data/model/db_models/device_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/device_kind_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/room_model_entity.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/device_kinds_unique.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/device_kinds_unique_with_board.dart';

class DeviceInputController extends GetxController {
  int deviceId = 0;
  int deviceKindId = 0;
  int roomId = 0;
  int relayId = 0;
  List<RoomModelEntity> rooms = [];
  List<DeviceKindEntity> deviceKinds = [];
  List<DeviceKindsUnique> devAllInstance = [];
  List<DeviceKindsUniqueWithBoard> devAllInstanceWithBoard = [];

  /*RelayNoTime deviceStatus = RelayNoTime();*/
  bool edited = false;
  late TextEditingController deviceNameTC;
  late TextEditingController roomIdTC;
  late TextEditingController lastStateTC;
  late TextEditingController deviceKindIdTC;
  late TextEditingController deviceKindIdIdTC;

  @override
  void onInit() {
    deviceNameTC = TextEditingController();
    roomIdTC = TextEditingController();
    lastStateTC = TextEditingController();
    deviceKindIdTC = TextEditingController();
    deviceKindIdIdTC = TextEditingController();
    super.onInit();
  }

  void init() {
    /*deviceStatus.onValue = true;*/
    deviceId = int.parse(Get.arguments['id']);
    if (Get.arguments['device_kind_id'] != null) {
      deviceKindId = int.parse(Get.arguments['device_kind_id']);
    }
    if (Get.arguments['room_id'] != null) {
      roomId = int.parse(Get.arguments['room_id']);
    }
    if (kDebugMode) {
      print('deviceKind_id:$deviceId');
    }
    if (deviceId != 0) {
      DatabaseHelper.instance.getDeviceById(deviceId).then((value) async {
        if (kDebugMode) {
          print(value!.toJson().toString());
        }
        deviceNameTC.text = value!.deviceName;
        deviceKindIdTC.text = value.deviceKindId.toString();
        deviceKindIdIdTC.text = value.deviceKindIdId.toString();
        roomIdTC.text = value.roomId.toString();
        lastStateTC.text = value.lastState.toString();
        getData();
        update();
      });
    }
    if (deviceKindId != 0) {
      deviceKindIdTC.text = deviceKindId.toString();
    }
    if (roomId != 0) {
      roomIdTC.text = roomId.toString();
    }
    getData();
  }

  /*lastStateTC.text = jsonEncode(deviceStatus.toJson());*/
  getData() {
    getActiveRooms();
    getActiveDeviceKinds();
    getActiveDeviceKindRelays();
  }

  getActiveDeviceKindRelays() {
    if (deviceKindIdTC.text.isNotEmpty) {
      DatabaseHelper.instance
          .getDeviceKindsAllInstance(int.parse(deviceKindIdTC.text),
              deviceId: deviceId)
          .then((value) async {
        devAllInstance = value;
        devAllInstanceWithBoard = [];
        for (var dev in devAllInstance) {
          devAllInstanceWithBoard.add(DeviceKindsUniqueWithBoard(
              deviceKindsUnique: dev,
              boardsModelEntity:
                  await DatabaseHelper.instance.getBoardById(dev.boardId!)));
        }
        if (kDebugMode) {
          for (DeviceKindsUnique r in devAllInstance) {
            print(r.toJson().toString());
          }
          print('im here:${deviceKindIdTC.text}');
        }
        update();
      });
    }
  }

  getActiveRooms() async {
    DatabaseHelper.instance.getActiveRooms().then((value) {
      getApplicationDocumentsDirectory().then((valueDir) {
        String path = '${valueDir.path}/rooms';
        rooms = value.map((e) {
          e.roomImage = '$path/${e.roomImage!}';
          return e;
        }).toList();
        if (kDebugMode) {
          print('room is:$rooms');
        }
        update();
      });
    });
  }

  getActiveDeviceKinds() async {
    DatabaseHelper.instance.getActiveDeviceKinds().then((value) {
      deviceKinds = value;
      update();
    });
  }

  Future<bool> insertDevice() async {
    int result = await DatabaseHelper.instance.insertDevice(
        deviceNameTC.text,
        int.parse(deviceKindIdTC.text),
        int.parse(deviceKindIdIdTC.text),
        int.parse(roomIdTC.text),
        lastStateTC.text);
    if (result > 0) {
      update();
      HomeController homeController = Get.find<HomeController>();
      homeController.getActiveDeviceKind();
      homeController.getActiveRooms();
    }
    return result > 0;
  }

  Future<bool> insertOrEditDevice() async {
    if (deviceId == 0) {
      return await insertDevice();
    } else {
      if (kDebugMode) {
        print('deviceKindId:$deviceId');
      }
      //showCustomSnackBar('here');
      return await updateDevice();
    }
  }

  Future<bool> updateDevice() async {
    DatabaseHelper db = DatabaseHelper.instance;
    DeviceModelEntity? deviceModel = await db.getDeviceById(deviceId);
    if (kDebugMode) {
      print('edited:$edited');
    }
    if (!edited) {
      return false;
    }
    if (deviceModel!.deviceName != deviceNameTC.text ||
        deviceModel.roomId.toString() != roomIdTC.text ||
        deviceModel.lastState != lastStateTC.text ||
        deviceModel.deviceKindId.toString() != deviceKindIdTC.text ||
        deviceModel.deviceKindIdId.toString() != deviceKindIdIdTC.text) {
      DatabaseHelper db = DatabaseHelper.instance;
      int result = await db.updateDeviceById(
          deviceId,
          deviceNameTC.text,
          int.parse(roomIdTC.text),
          lastStateTC.text,
          int.parse(deviceKindIdTC.text),
          int.parse(deviceKindIdIdTC.text));
      update();
      HomeController homeController = Get.find<HomeController>();
      homeController.getActiveDeviceKind();
      homeController.getActiveRooms();
      return result > 0;
    }
    return false;
  }
}
