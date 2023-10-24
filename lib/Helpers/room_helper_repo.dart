import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:turkeysh_smart_home/Helpers/database_helper.dart';
import 'package:turkeysh_smart_home/Helpers/sms_helper_repo.dart';
import 'package:turkeysh_smart_home/Utils/app_tables_names.dart';
import 'package:turkeysh_smart_home/data/model/db_models/boards_model_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/device_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/dimmer_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/motion_detector_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/relay_1_time_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/relay_3_time_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/room_model_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/sensor_detection_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/sensor_setter_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/sensor_type_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/setting_entity.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/dimmer_with_device.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/motion_detector_with_device.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/relay_1_time_with_device.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/relay_3_time_with_device.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/room_with_detail_device_kind.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/sensor_detector_with_device.dart';

class RoomHelperRepo {
  RoomHelperRepo._privateConstructor();

  static final RoomHelperRepo instance = RoomHelperRepo._privateConstructor();

  Future<List<RoomWithFullDetailsDeviceKind>?>
      getRoomsWithFullDetailsDeviceKindDevices(
          {int? roomId, int? deviceKindId}) async {
    // Database db = await DatabaseHelper.instance.database;
    List<String> activeTableNames =
        await DatabaseHelper.instance.getActiveTableNames();
    List<RoomModelEntity> rooms =
        await DatabaseHelper.instance.getActiveRooms();
    if (roomId != null) {
      rooms = rooms.where((element) => element.id == roomId).toList();
    }
    if (rooms.isEmpty) {
      return null;
    }
    String deviceKindTblName = '';
    if (deviceKindId != null) {
      deviceKindTblName =
          await DatabaseHelper.instance.getTableDeviceKind(deviceKindId);
      /*if (kDebugMode) {
        print('deviceKindTblName:' + deviceKindTblName.toString());
      }*/
      activeTableNames = activeTableNames
          .where((element) => (element == deviceKindTblName))
          .toList();
    }
    /*if (kDebugMode) {
      print('activeTableNames:' + activeTableNames.toString());
    }*/
    List<RoomWithFullDetailsDeviceKind>? roomsWithFullDetail = [];
    for (var room in rooms) {
      RoomWithFullDetailsDeviceKind roomWithFullDetailsDeviceKind =
          RoomWithFullDetailsDeviceKind();
      roomWithFullDetailsDeviceKind.room =
          await DatabaseHelper.instance.getRoomById(room.id!);
      if (activeTableNames.contains(AppTableNames.tempDetectorTbl)) {
        roomWithFullDetailsDeviceKind.tempDetects =
            await getActiveTempDetectorOfRoom(room.id!);
      }
      if (activeTableNames.contains(AppTableNames.gasDetectionTbl)) {
        roomWithFullDetailsDeviceKind.gasSensors =
            await getActiveGasDetectorOfRoom(room.id!);
      }
      if (activeTableNames.contains(AppTableNames.humidityDetectionTbl)) {
        roomWithFullDetailsDeviceKind.humidSensors =
            await getActiveHumidDetectorOfRoom(room.id!);
      }
      if (activeTableNames.contains(AppTableNames.soilDetectionTbl)) {
        roomWithFullDetailsDeviceKind.soilSensors =
            await getActiveSoilDetectorOfRoom(room.id!);
      }
      if (activeTableNames.contains(AppTableNames.dimmerTbl)) {
        roomWithFullDetailsDeviceKind.dimmers =
            await getActiveDimmerOfRoom(room.id!);
      }
      if (activeTableNames.contains(AppTableNames.motionDetectorTbl)) {
        roomWithFullDetailsDeviceKind.motionDetectors =
            await getActiveMotionDetectorOfRoom(room.id!);
      }
      if (activeTableNames.contains(AppTableNames.relay1TimesTbl)) {
        roomWithFullDetailsDeviceKind.relay1Times =
            await getActiveRelay1TimeOfRoom(room.id!);
      }
      if (activeTableNames.contains(AppTableNames.relay3TimesTbl)) {
        roomWithFullDetailsDeviceKind.relay3Times =
            await getActiveRelay3TimeOfRoom(room.id!);
      }
      roomsWithFullDetail.add(roomWithFullDetailsDeviceKind);
    }
    return roomsWithFullDetail;
  }

  Future<List<SensorDetectorWithDevice>?> getActiveTempDetectorOfRoom(
      int roomId) async {
    int deviceKindId = await DatabaseHelper.instance
        .getActiveDeviceKindId(AppTableNames.tempDetectorTbl);
    List<DeviceModelEntity> devices =
        await getActiveDevicesOfRoomDeviceKindId(roomId, deviceKindId);
    List<SensorDetectorWithDevice> temp1 = [];
    for (var e in devices) {
      SensorDetectionEntity temp = await getActiveTempDetectorOfDevice(e);
      SensorTypeModel sensorModel =
          await getActiveSensorModelById(temp.sensorTypeId!);
      temp1.add(SensorDetectorWithDevice(
          gsmControllerBoard: await SMSHelperRepo.instance
              .getGSMBoardOfBoard(boardId: temp.boardId!),
          wifiControllerBoard: await SMSHelperRepo.instance
              .getWifiBoardOfBoard(boardId: temp.boardId!),
          sensorDetectionEntity: temp,
          device: e,
          sensorTypeModel: sensorModel));
    }
    return temp1.isEmpty ? null : temp1;
  }

  Future<List<SensorDetectorWithDevice>?> getActiveGasDetectorOfRoom(
      int roomId) async {
    int deviceKindId = await DatabaseHelper.instance
        .getActiveDeviceKindId(AppTableNames.gasDetectionTbl);
    List<DeviceModelEntity> devices =
        await getActiveDevicesOfRoomDeviceKindId(roomId, deviceKindId);
    List<SensorDetectorWithDevice> temp10 = [];
    for (var e in devices) {
      SensorDetectionEntity temp = await getActiveGasDetectorOfDevice(e);
      SensorTypeModel sensorModel =
          await getActiveSensorModelById(temp.sensorTypeId!);
      temp10.add(SensorDetectorWithDevice(
          gsmControllerBoard: await SMSHelperRepo.instance
              .getGSMBoardOfBoard(boardId: temp.boardId!),
          wifiControllerBoard: await SMSHelperRepo.instance
              .getWifiBoardOfBoard(boardId: temp.boardId!),
          sensorDetectionEntity: temp,
          device: e,
          sensorTypeModel: sensorModel));
    }
    return temp10.isEmpty ? null : temp10;
  }

  Future<List<SensorDetectorWithDevice>?> getActiveHumidDetectorOfRoom(
      int roomId) async {
    int deviceKindId = await DatabaseHelper.instance
        .getActiveDeviceKindId(AppTableNames.humidityDetectionTbl);
    List<DeviceModelEntity> devices =
        await getActiveDevicesOfRoomDeviceKindId(roomId, deviceKindId);
    List<SensorDetectorWithDevice> temp10 = [];
    for (var e in devices) {
      SensorDetectionEntity temp = await getActiveHumidDetectorOfDevice(e);
      SensorTypeModel sensorModel =
          await getActiveSensorModelById(temp.sensorTypeId!);
      temp10.add(SensorDetectorWithDevice(
          sensorDetectionEntity: temp,
          device: e,
          gsmControllerBoard: await SMSHelperRepo.instance
              .getGSMBoardOfBoard(boardId: temp.boardId!),
          wifiControllerBoard: await SMSHelperRepo.instance
              .getWifiBoardOfBoard(boardId: temp.boardId!),
          sensorTypeModel: sensorModel));
    }
    return temp10.isEmpty ? null : temp10;
  }

  Future<List<SensorDetectorWithDevice>?> getActiveSoilDetectorOfRoom(
      int roomId) async {
    int deviceKindId = await DatabaseHelper.instance
        .getActiveDeviceKindId(AppTableNames.soilDetectionTbl);
    List<DeviceModelEntity> devices =
        await getActiveDevicesOfRoomDeviceKindId(roomId, deviceKindId);
    List<SensorDetectorWithDevice> temp10 = [];
    for (var e in devices) {
      SensorDetectionEntity temp = await getActiveSoilDetectorOfDevice(e);
      SensorTypeModel sensorModel =
          await getActiveSensorModelById(temp.sensorTypeId!);
      temp10.add(SensorDetectorWithDevice(
          gsmControllerBoard: await SMSHelperRepo.instance
              .getGSMBoardOfBoard(boardId: temp.boardId!),
          wifiControllerBoard: await SMSHelperRepo.instance
              .getWifiBoardOfBoard(boardId: temp.boardId!),
          sensorDetectionEntity: temp,
          device: e,
          sensorTypeModel: sensorModel));
    }
    return temp10.isEmpty ? null : temp10;
  }

  Future<List<DimmerWithDevice>?> getActiveDimmerOfRoom(int roomId) async {
    int deviceKindId = await DatabaseHelper.instance
        .getActiveDeviceKindId(AppTableNames.dimmerTbl);
    List<DeviceModelEntity> devices =
        await getActiveDevicesOfRoomDeviceKindId(roomId, deviceKindId);
    List<DimmerWithDevice> temp10 = [];
    for (var e in devices) {
      DimmerEntity temp = await getActiveDimmerOfDevice(e);
      temp10.add(DimmerWithDevice(
          dimmerEntity: temp,
          device: e,
          gsmControllerBoard: await SMSHelperRepo.instance
              .getGSMBoardOfBoard(boardId: temp.boardId!),
          wifiControllerBoard: await SMSHelperRepo.instance
              .getWifiBoardOfBoard(boardId: temp.boardId!)));
    }
    return temp10.isEmpty ? null : temp10;
  }

  Future<List<MotionDetectorWithDevice>?> getActiveMotionDetectorOfRoom(
      int roomId) async {
    int deviceKindId = await DatabaseHelper.instance
        .getActiveDeviceKindId(AppTableNames.motionDetectorTbl);
    List<DeviceModelEntity> devices =
        await getActiveDevicesOfRoomDeviceKindId(roomId, deviceKindId);
    List<MotionDetectorWithDevice> temp10 = [];
    for (var e in devices) {
      MotionDetectorEntity temp = await getActiveMotionDetectorOfDevice(e);
      bool modeNormal = await getIsModeNormal(temp.boardId!);
      temp10.add(MotionDetectorWithDevice(
          gsmControllerBoard: await SMSHelperRepo.instance
              .getGSMBoardOfBoard(boardId: temp.boardId!),
          wifiControllerBoard: await SMSHelperRepo.instance
              .getWifiBoardOfBoard(boardId: temp.boardId!),
          motionDetectorEntity: temp,
          device: e,
          modeNormal: modeNormal));
    }
    return temp10.isEmpty ? null : temp10;
  }

  Future<List<Relay1TimeWithDevice>?> getActiveRelay1TimeOfRoom(
      int roomId) async {
    int deviceKindId = await DatabaseHelper.instance
        .getActiveDeviceKindId(AppTableNames.relay1TimesTbl);
    List<DeviceModelEntity> devices =
        await getActiveDevicesOfRoomDeviceKindId(roomId, deviceKindId);
    List<Relay1TimeWithDevice> temp10 = [];
    for (var e in devices) {
      Relay1TimeEntity temp = await getActiveRelay1TimeOfDevice(e);
      bool timeEnabled = (temp.uniqueId! <= 8 &&
          (await DatabaseHelper.instance.getBoardById(temp.boardId))!
                  .uniqueID ==
              1);
      bool normalMode = await getIsModeNormal((await SMSHelperRepo.instance
              .getGSMBoardOfBoard(boardId: temp.boardId))!
          .id!);
      temp10.add(Relay1TimeWithDevice(
          relay1TimeEntity: temp,
          gsmControllerBoard: await SMSHelperRepo.instance
              .getGSMBoardOfBoard(boardId: temp.boardId),
          wifiControllerBoard: await SMSHelperRepo.instance
              .getWifiBoardOfBoard(boardId: temp.boardId),
          timeEnabled: timeEnabled,
          normalMode: normalMode,
          device: e));
    }
    return temp10.isEmpty ? null : temp10;
  }

  Future<List<Relay3TimeWithDevice>?> getActiveRelay3TimeOfRoom(
      int roomId) async {
    int deviceKindId = await DatabaseHelper.instance
        .getActiveDeviceKindId(AppTableNames.relay3TimesTbl);
    /*if (kDebugMode) {
      print('141-deviceKindId:' + deviceKindId.toString());
    }*/
    List<DeviceModelEntity> devices =
        await getActiveDevicesOfRoomDeviceKindId(roomId, deviceKindId);
    List<Relay3TimeWithDevice> temp10 = [];
    /*if (kDebugMode) {
      print('147-' + devices.toString());
    }*/
    for (var device in devices) {
      Relay3TimeEntity temp = await getActiveRelay3TimeOfDevice(device);
      bool normalMode = await getIsModeNormal(temp.boardId);
      temp10.add(Relay3TimeWithDevice(
          relay3timeEntity: temp,
          modeNormal: normalMode,
          device: device,
          gsmController: await SMSHelperRepo.instance
              .getGSMBoardOfBoard(boardId: temp.boardId),
          wifiController: await SMSHelperRepo.instance
              .getWifiBoardOfBoard(boardId: temp.boardId)));
    }
    /*if (kDebugMode) {
      print('152:' + temp10.toString());
    }*/
    return temp10.isEmpty ? null : temp10;
  }

  Future<bool> getIsModeNormal(int boardId) async {
    BoardsModelEntity? board =
        await DatabaseHelper.instance.getBoardById(boardId);
    if (board == null) {
      return false;
    } else {
      SettingEntity? settingEntity =
          await getSetting(boardId: boardId, uniqueId: 7);
      if (settingEntity == null) {
        return false;
      } else {
        return settingEntity.value!;
      }
    }
  }

  Future<SettingEntity?> getSetting(
      {required int boardId, required int uniqueId}) async {
    Database db = await DatabaseHelper.instance.database;
    var setting = await db.query(AppTableNames.settingsTbl,
        where: 'board_id=? and active=? and unique_id=?',
        whereArgs: [boardId, 1, uniqueId]);
    return setting.isEmpty
        ? null
        : setting.map((e) => SettingEntity.fromJson(e)).toList().first;
  }

  Future<List<DeviceModelEntity>> getActiveDevicesOfRoomDeviceKindId(
      int roomId, int deviceKindId) async {
    Database db = await DatabaseHelper.instance.database;
    var devices = await db.query(AppTableNames.devicesTbl,
        whereArgs: [roomId, deviceKindId, 1],
        where: 'room_id=? and device_kind_id=? and active=?');
    /*if (kDebugMode) {
      print('184-devices:' + devices.toString());
    }*/
    List<DeviceModelEntity>? deviceList = devices.isNotEmpty
        ? devices.map((e) => DeviceModelEntity.fromJson(e)).toList()
        : [];
    return deviceList;
  }

  Future<SensorSetterEntity> getActiveTempSetterOfDevice(
      DeviceModelEntity modelEntity) async {
    Database db = await DatabaseHelper.instance.database;
    var temp10 = await db.query(AppTableNames.sensorSetterTbl,
        where: 'id=? and active=?', whereArgs: [modelEntity.deviceKindIdId, 1]);
    return temp10.map((e) => SensorSetterEntity.fromJson(e)).toList()[0];
  }

  Future<SensorDetectionEntity> getActiveTempDetectorOfDevice(
      DeviceModelEntity modelEntity) async {
    Database db = await DatabaseHelper.instance.database;
    var temp10 = await db.query(AppTableNames.tempDetectorTbl,
        where: 'id=? and active=?', whereArgs: [modelEntity.deviceKindIdId, 1]);
    return temp10.map((e) => SensorDetectionEntity.fromJson(e)).toList()[0];
  }

  Future<SensorDetectionEntity> getActiveGasDetectorOfDevice(
      DeviceModelEntity modelEntity) async {
    Database db = await DatabaseHelper.instance.database;
    var temp10 = await db.query(AppTableNames.gasDetectionTbl,
        where: 'id=? and active=?', whereArgs: [modelEntity.deviceKindIdId, 1]);
    return temp10.map((e) => SensorDetectionEntity.fromJson(e)).toList()[0];
  }

  Future<SensorDetectionEntity> getActiveSoilDetectorOfDevice(
      DeviceModelEntity modelEntity) async {
    Database db = await DatabaseHelper.instance.database;
    var temp10 = await db.query(AppTableNames.soilDetectionTbl,
        where: 'id=? and active=?', whereArgs: [modelEntity.deviceKindIdId, 1]);
    return temp10.map((e) => SensorDetectionEntity.fromJson(e)).toList()[0];
  }

  Future<SensorDetectionEntity> getActiveHumidDetectorOfDevice(
      DeviceModelEntity modelEntity) async {
    Database db = await DatabaseHelper.instance.database;
    var temp10 = await db.query(AppTableNames.humidityDetectionTbl,
        where: 'id=? and active=?', whereArgs: [modelEntity.deviceKindIdId, 1]);
    return temp10.map((e) => SensorDetectionEntity.fromJson(e)).toList()[0];
  }

  Future<DimmerEntity> getActiveDimmerOfDevice(
      DeviceModelEntity modelEntity) async {
    Database db = await DatabaseHelper.instance.database;
    var temp10 = await db.query(AppTableNames.dimmerTbl,
        where: 'id=? and active=?', whereArgs: [modelEntity.deviceKindIdId, 1]);
    //debugPrint('dimmer+${temp10}');
    return temp10.map((e) => DimmerEntity.fromJson(e)).toList()[0];
  }

  Future<MotionDetectorEntity> getActiveMotionDetectorOfDevice(
      DeviceModelEntity modelEntity) async {
    Database db = await DatabaseHelper.instance.database;
    var temp10 = await db.query(AppTableNames.motionDetectorTbl,
        where: 'id=? and active=?', whereArgs: [modelEntity.deviceKindIdId, 1]);
    return temp10.map((e) => MotionDetectorEntity.fromJson(e)).toList()[0];
  }

  Future<Relay1TimeEntity> getActiveRelay1TimeOfDevice(
      DeviceModelEntity modelEntity) async {
    Database db = await DatabaseHelper.instance.database;
    var temp10 = await db.query(AppTableNames.relay1TimesTbl,
        where: 'id=? and active=?', whereArgs: [modelEntity.deviceKindIdId, 1]);
    return temp10.map((e) => Relay1TimeEntity.fromJson(e)).toList()[0];
  }

  Future<Relay3TimeEntity> getActiveRelay3TimeOfDevice(
      DeviceModelEntity modelEntity) async {
    Database db = await DatabaseHelper.instance.database;
    var temp10 = await db.query(AppTableNames.relay3TimesTbl,
        where: 'id=? and active=?', whereArgs: [modelEntity.deviceKindIdId, 1]);
    return temp10.map((e) => Relay3TimeEntity.fromJson(e)).toList()[0];
  }

  Future<SensorTypeModel> getActiveSensorModelById(int sensorTypeId) async {
    Database db = await DatabaseHelper.instance.database;
    var sensor = await db.query(AppTableNames.sensorTypeTbl,
        where: 'id=? and active=?', whereArgs: [sensorTypeId, 1]);
    return sensor.map((e) => SensorTypeModel.fromJson(e)).toList().first;
  }

  Future<bool> isGsmBoardUsed({required int gsmBoardId}) async {
    return (await getBoardsWithThisGsm(gsmBoardId: gsmBoardId)) != null;
  }

  Future<List<BoardsModelEntity>?> getBoardsWithThisGsm(
      {required int gsmBoardId}) async {
    Database db = await DatabaseHelper.instance.database;
    var boards = await db.query(AppTableNames.boardsTbl,
        where: 'active=? and sms_controller_board_id=?',
        whereArgs: [1, gsmBoardId]);
    return boards.isEmpty
        ? null
        : boards.map((e) => BoardsModelEntity.fromJson(e)).toList();
  }
}
