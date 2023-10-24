import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';
import 'package:turkeysh_smart_home/Helpers/database_helper.dart';
import 'package:turkeysh_smart_home/Helpers/room_helper_repo.dart';
import 'package:turkeysh_smart_home/Helpers/sensor_setter_helper_repo.dart';
import 'package:turkeysh_smart_home/Utils/app_tables_names.dart';
import 'package:turkeysh_smart_home/data/model/db_models/sensor_type_entity.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/sensor_setter_with_device.dart';

class ConditionSetterListController extends GetxController {
  List<SensorSetterWithDevices> setterList = [];
  bool editOffset = false;
  late TextEditingController offsetTC;

  @override
  void onInit() {
    offsetTC = TextEditingController();
    getConditionSetters();
    super.onInit();
  }

  Future<void> delCondSeter() async {
    Database db = await DatabaseHelper.instance.database;
    db.delete(AppTableNames.sensorSetterTbl);
    update();
  }

  @override
  void dispose() {
    offsetTC.dispose();
    super.dispose();
  }

  void getConditionSetters() async {
    SensorSetterHelperRepo.instance
        .getActiveSensorSetters()
        .then((value) async {
      setterList = [];
      if (value.isNotEmpty) {
        for (var val in value) {
          SensorTypeModel sensorTypeModel = await RoomHelperRepo.instance
              .getActiveSensorModelById(val.sensorTypeId!);
          setterList.add(SensorSetterWithDevices(
              sensorSetterEntity: val,
              devicesMax: await DatabaseHelper.instance
                  .getDevicesFromIdList(val.sensorMaxDevices!),
              boardsModelEntity: (await DatabaseHelper.instance
                  .getBoardById(val.inputBoardId!))!,
              sensorTypeModel: sensorTypeModel,
              devicesMin: await DatabaseHelper.instance
                  .getDevicesFromIdList(val.sensorMinDevices!),
              sensors: await SensorSetterHelperRepo.instance
                  .getSensorsFromSensorTypeModelTbl(
                      val.sensorDetectorIds!, sensorTypeModel.sensorTblName!)));
        }
      }
      update();
    });
  }
}
