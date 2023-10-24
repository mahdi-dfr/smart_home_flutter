import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:turkeysh_smart_home/Helpers/room_helper_repo.dart';
import 'package:turkeysh_smart_home/Helpers/scenario_helper_repo.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/room_with_detail_device_kind.dart';

class ScenarioInputController extends GetxController
    with GetSingleTickerProviderStateMixin {
  late TextEditingController scenarioNameTC;
  late List<Tab> tabs;
  late TabController controller;
  late List<RoomWithFullDetailsDeviceKind> roomsWithFullDetailsDeviceKind;
  bool edited = false;
  int scenarioId = 0;
  bool loading = true;

  void init() {
    scenarioId = int.parse(Get.arguments['id']);
    if (scenarioId != 0) {
      //Todo Update Scenario
      /*DatabaseHelper.instance.get(boardId).then((value) async {
        boardNameTC.text = value!.boardName;
*/ /*
        boardUniqueIDTC.text = value.uniqueID.toString();
*/ /*
        boardTypeId = value.boardType!;
        update();
      });*/
    }
  }

  @override
  void dispose() {
    scenarioNameTC.dispose();
    controller.dispose();
    super.dispose();
  }

  void getDataInitial() {
    loading = true;
    tabs = <Tab>[];
    RoomHelperRepo.instance
        .getRoomsWithFullDetailsDeviceKindDevices()
        .then((value) async {
      roomsWithFullDetailsDeviceKind = value ?? [];
      for (RoomWithFullDetailsDeviceKind data
          in roomsWithFullDetailsDeviceKind) {
        tabs.add(Tab(
          text: data.room!.roomName,
        ));

        ////debugPrint('room:' + data.toString());
      }
      controller = TabController(vsync: this, length: tabs.length);
      controller.addListener(() {
        ////debugPrint('controller Index:' + controller.index.toString());
      });
      loading = false;
      update();
    });
  }

  bool checkInputs() {
    if (scenarioNameTC.text.isEmpty) {
      return false;
    }
    return true;
  }

  Future<bool> insertOrEditScenario() async {
    if (scenarioId == 0) {
      return await insertScenario();
    } else {
      if (kDebugMode) {
        print('scenarioId:$scenarioId');
      }
      //showCustomSnackBar('here');
      return await updateScenario();
    }
  }

  @override
  void onInit() {
    getDataInitial();
    scenarioNameTC = TextEditingController();
    //getActiveBoardType();
    update();
    super.onInit();
  }

  Future<bool> insertScenario() async {
    bool result = true;
    int scenarioId =
        await ScenarioHelperRepo.instance.insertScenario(scenarioNameTC.text);
    for (var r in roomsWithFullDetailsDeviceKind) {
      if (r.relay3Times != null && r.relay3Times!.isNotEmpty) {
        for (var relay3T in r.relay3Times!) {
          result = result &&
              await ScenarioHelperRepo.instance.insertScenarioDevice(
                  deviceId: relay3T.device!.id!,
                  scenarioId: scenarioId,
                  status: jsonEncode(relay3T.relay3timeEntity.toJson()));
        }
      }
      if (r.relay1Times != null && r.relay1Times!.isNotEmpty) {
        for (var relay1T in r.relay1Times!) {
          result = result &&
              await ScenarioHelperRepo.instance.insertScenarioDevice(
                  deviceId: relay1T.device!.id!,
                  scenarioId: scenarioId,
                  status: jsonEncode(relay1T.relay1TimeEntity.toJson()));
        }
      }
      if (r.motionDetectors != null && r.motionDetectors!.isNotEmpty) {
        for (var motionDetector in r.motionDetectors!) {
          result = result &&
              await ScenarioHelperRepo.instance.insertScenarioDevice(
                  deviceId: motionDetector.device!.id!,
                  scenarioId: scenarioId,
                  status:
                      jsonEncode(motionDetector.motionDetectorEntity.toJson()));
        }
      }
      if (r.dimmers != null && r.dimmers!.isNotEmpty) {
        for (var dimmer in r.dimmers!) {
          result = result &&
              await ScenarioHelperRepo.instance.insertScenarioDevice(
                  deviceId: dimmer.device!.id!,
                  scenarioId: scenarioId,
                  status: jsonEncode(dimmer.dimmerEntity.toJson()));
        }
      }
    }
    return result;
  }

  updateScenario() {}
}
