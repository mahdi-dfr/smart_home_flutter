import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:turkeysh_smart_home/Helpers/database_helper.dart';
import 'package:turkeysh_smart_home/Views/base/custom_snackbar.dart';
import 'package:turkeysh_smart_home/Widgets/keys.dart';
import 'package:turkeysh_smart_home/data/model/db_models/device_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/device_kind_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/room_model_entity.dart';

class HomeController extends GetxController {
  List<RoomModelEntity> rooms = [];
  List<DeviceKindEntity> deviceKind = [];
  BuildContext? ctx;

  @override
  void onInit() {
    getActiveRooms();
    getActiveDeviceKind();
    super.onInit();
  }

  startIntro() {
    //ShowCaseWidget.of(ctx!)!.startShowCase([five]);
  }

  void getActiveRooms() {
    DatabaseHelper.instance.getActiveRooms().then((value) {
      getApplicationDocumentsDirectory().then((valueDir) {
        String path = '${valueDir.path}/rooms';
        rooms = value.map((e) {
          e.roomImage = '$path/${e.roomImage!}';
          return e;
        }).toList();
        update();
      });
    });
  }

  void deleteRoomById(int id) {
    DatabaseHelper.instance.deleteRoomById(id).then((value) async {
      if (value == 0) {
        showCustomSnackBar('delete_room_failed'.tr);
        update();
      } else {
        getActiveRooms();
      }
    });
  }

  Future<RoomModelEntity?> getRoomsById(int id) async {
    return await DatabaseHelper.instance.getRoomById(id);
  }

  void getActiveDeviceKind() {
    DatabaseHelper.instance.getActiveDeviceKinds().then((value) {
      /*for (var e in value) {
        //debugPrint('device kind is:' + e.toJson().toString());
      }*/
      deviceKind = value;
      update();
    });
  }

  Future<List<DeviceModelEntity>> getDevicesByDeviceKindId(
      int deviceKindId) async {
    return await DatabaseHelper.instance
        .getActiveDevicesOfDeviceKindById(deviceKindId);
  }

  Future<bool> deleteDeviceKindById(int? id) async {
    bool result = await DatabaseHelper.instance.deleteDeviceKindById(id!);
    getActiveDeviceKind();
    return result;
  }
}
