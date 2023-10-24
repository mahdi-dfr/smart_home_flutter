import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';
import 'package:turkeysh_smart_home/Helpers/database_helper.dart';
import 'package:turkeysh_smart_home/Helpers/sensor_setter_helper_repo.dart';
import 'package:turkeysh_smart_home/Helpers/setting_helper_repo.dart';
import 'package:turkeysh_smart_home/Utils/app_constants.dart';
import 'package:turkeysh_smart_home/Utils/app_tables_names.dart';
import 'package:turkeysh_smart_home/data/model/body/phone_number.dart';
import 'package:turkeysh_smart_home/data/model/db_models/board_type_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/boards_model_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/device_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/dimmer_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/motion_detector_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/relay_1_time_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/relay_3_time_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/sensor_detection_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/setting_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/sms_contact_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/sms_entity.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/sensor_detection_with_device.dart';
import 'package:turkeysh_smart_home/extensions/int_ext.dart';

class SMSHelperRepo {
  SMSHelperRepo._privateConstructor();

  static final SMSHelperRepo instance = SMSHelperRepo._privateConstructor();

  Future<int> insertSMS(SmsEntity smsEntity) async {
    Database db = await DatabaseHelper.instance.database;
    return await db.insert(AppTableNames.smsSendTbl, smsEntity.toJson());
  }

  Future<SmsEntity?> getSMSEntity({required int id}) async {
    Database db = await DatabaseHelper.instance.database;
    var sms = await db
        .query(AppTableNames.smsSendTbl, where: 'id=?', whereArgs: [id]);
    return sms.isNotEmpty
        ? sms.map((e) => SmsEntity.fromJson(e)).toList().first
        : null;
  }

  Future<int> updateSMS({required int id, required SmsEntity smsEntity}) async {
    Database db = await DatabaseHelper.instance.database;
    return await db.update(AppTableNames.smsSendTbl, smsEntity.toJson(),
        whereArgs: [id], where: 'id=?');
  }

  Future<bool> updateSend({required int id, required bool send}) async {
    SmsEntity? smsEntity = await getSMSEntity(id: id);
    if (smsEntity != null) {
      smsEntity.send = send;
      smsEntity.timeSend = DateTime.now().millisecondsSinceEpoch;
      smsEntity.updatedAt = DateTime.now().millisecondsSinceEpoch;
      return (await updateSMS(id: id, smsEntity: smsEntity) > 0);
    }
    return true;
  }

  Future<bool> updateCallback({required int id, required bool callback}) async {
    SmsEntity? smsEntity = await getSMSEntity(id: id);
    if (smsEntity != null) {
      smsEntity.callback = callback;
      smsEntity.timeCallback = DateTime.now().millisecondsSinceEpoch;
      smsEntity.updatedAt = DateTime.now().millisecondsSinceEpoch;
      return (await updateSMS(id: id, smsEntity: smsEntity) > 0);
    }
    return true;
  }

  Future<bool> runQuery({required int sendCode}) async {
    SmsEntity? smsEntity = await getSMSEntity(id: sendCode);
    Database db = await DatabaseHelper.instance.database;
    if (smsEntity != null && !smsEntity.runQuery!) {
      await updateCallback(id: sendCode, callback: true);
      for (String sql in smsEntity.queryTxt!) {
        await db.rawQuery(sql);
      }
      await updateRunQuery(id: sendCode, runQuery: true);
      return true;
    }
    return false;
  }

  Future<bool> updateRunQuery({required int id, required bool runQuery}) async {
    SmsEntity? smsEntity = await getSMSEntity(id: id);
    if (smsEntity != null) {
      smsEntity.runQuery = runQuery;
      smsEntity.timeQuery = DateTime.now().millisecondsSinceEpoch;
      smsEntity.updatedAt = DateTime.now().millisecondsSinceEpoch;
      return (await updateSMS(id: id, smsEntity: smsEntity) > 0);
    }
    return true;
  }

  Future<bool> updateSMSContent(
      {required int id, required String smsContent}) async {
    SmsEntity? smsEntity = await getSMSEntity(id: id);
    if (smsEntity != null) {
      smsEntity.smsContent = smsContent;
      smsEntity.updatedAt = DateTime.now().millisecondsSinceEpoch;
      return (await updateSMS(id: id, smsEntity: smsEntity) > 0);
    }
    return true;
  }

  Future<bool> callbackQueryRun({required int id}) async {
    Database db = await DatabaseHelper.instance.database;
    SmsEntity? smsEntity = await getSMSEntity(id: id);
    if (smsEntity == null) {
      return false;
    } else {
      if (smsEntity.queryTxt != null && smsEntity.queryTxt!.isNotEmpty) {
        for (String qryTxt in smsEntity.queryTxt!) {
          await db.rawQuery(qryTxt);
        }
      }
      await updateRunQuery(id: id, runQuery: true);
    }
    return true;
  }

  Future<int> insertSmsAndCode(
      {required String phoneNumber,
      required BoardsModelEntity gsmBoard,
      required List<String> query}) async {
    SmsEntity smsEntity = SmsEntity(
        createdAt: DateTime.now().millisecondsSinceEpoch,
        updatedAt: DateTime.now().millisecondsSinceEpoch,
        phoneNumber: phoneNumber,
        uniqueId:
            await DatabaseHelper.instance.getUniqueId(AppTableNames.smsSendTbl),
        boardGsm: jsonEncode(gsmBoard.toJson()),
        callback: false,
        queryTxt: query,
        runQuery: false,
        send: false,
        active: true);
    Database db = await DatabaseHelper.instance.database;
    return db.insert(AppTableNames.smsSendTbl, smsEntity.toJson());
  }

  Future<BoardsModelEntity?> getGSMBoardOfBoard({required int boardId}) async {
    BoardsModelEntity? board =
        await DatabaseHelper.instance.getBoardById(boardId);
    if (board == null) {
      return null;
    } else {
      if (board.smsControllerBoardId == null) {
        if (((await SettingHelperRepo.instance.getGSMBoards() ?? [])
                .map((e) => e.id)
                .toList())
            .contains(boardId)) {
          return board;
        } else {
          return null;
        }
      } else {
        return await DatabaseHelper.instance
            .getBoardById(board.smsControllerBoardId!);
      }
    }
  }

  Future<BoardsModelEntity?> getWifiBoardOfBoard({required int boardId}) async {
    BoardsModelEntity? board =
        await DatabaseHelper.instance.getBoardById(boardId);
    //debugPrint('+++board:${board?.toJson().toString()}');
    if (board == null) {
      return null;
    } else {
      if (board.wifiControllerBoardId == null) {
        if (((await SettingHelperRepo.instance.getWifiBoards() ?? [])
                .map((e) => e.id)
                .toList())
            .contains(boardId)) {
          return board;
        } else {
          return null;
        }
      } else {
        return await DatabaseHelper.instance
            .getBoardById(board.smsControllerBoardId!);
      }
    }
  }

  Future<List<BoardTypeEntity>> getBoardTypesWithOutput(List<int> ids) async {
    Database db = await DatabaseHelper.instance.database;
    List ids1 = [...ids, 1];
    var boardTypes = await db.query(
      AppTableNames.boardTypeTbl,
      whereArgs: ids1,
      where: 'id IN (${ids.map((_) => '?').join(', ')}) and active=?',
      orderBy: "id ASC",
    );
    return boardTypes.isNotEmpty
        ? boardTypes.map((e) => BoardTypeEntity.fromJson(e)).toList()
        : [];
  }

  Future<List<Map<String, dynamic>>?> getAllDataFromScenario(
      int scenarioId) async {
    Database db = await DatabaseHelper.instance.database;
    List<Map<String, dynamic>> devices = await db.query(
        AppTableNames.scenariosDetailsTbl,
        where: 'scenario_id=? and active=?',
        whereArgs: [scenarioId, 1]);
    List<Map<String, dynamic>> devices2 =
        devices.map((e) => Map.of(e)).toList();
    devices2 = devices2.map((e) {
      e['status'] = jsonDecode(e['status']);
      /*e['status']['time1'] = jsonDecode(e['status']['time1']);
      e['status']['time2'] = jsonDecode(e['status']['time2']);
      e['status']['time3'] = jsonDecode(e['status']['time3']);*/
      return e;
    }).toList();
    return null;
/*for (var device in devices2) {
      device['status']['board_type_id'] = (await DatabaseHelper.instance
              .getBoardById(device['status']['board_id']))!
          .boardType!;
      device['status']['board_unique_id'] = (await DatabaseHelper.instance
              .getBoardById(device['status']['board_id']))!
          .uniqueID!;
    }
    var newMap = groupBy(devices2, (Map obj) => obj['status']['board_type_id']);
    debugPrint('new GroupBy' + newMap.toString());
    debugPrint('Scenario - devices:' + jsonEncode(devices2));*/
  }

  Future<Map<String, dynamic>?> getDeviceDataFromScenario(
      int scenarioId, int deviceId) async {
    Database db = await DatabaseHelper.instance.database;
    Map<String, dynamic> device = (await db.query(
            AppTableNames.scenariosDetailsTbl,
            where: 'scenario_id=? and active=? and device_id=?',
            whereArgs: [scenarioId, 1, deviceId]))
        .first;
    if (device.isEmpty) {
      return null;
    }
    Map<String, dynamic> device2 = Map.of(device);
    device2['status'] = jsonDecode(device2['status']);
    return device2;
  }

  Future<String> getString4Board4Scenario(
      BoardsModelEntity board, int scenarioId) async {
    String str = '${board.uniqueID}#';
    switch (board.boardType) {
      case 1:
        {
          List<Relay3TimeEntity> relays = await DatabaseHelper.instance
              .getActive3TimeRelaysOfBoardById(board.id!);
          for (var relay in relays) {
            if (relay.deviceId == 0) {
              str += '0';
            } else {
              Map<String, dynamic>? device =
                  await getDeviceDataFromScenario(scenarioId, relay.deviceId);
              if (device == null) {
                str += '0';
              } else {
                str += device['status']['is_on'];
              }
            }
          }
          List<MotionDetectorEntity> motions = await DatabaseHelper.instance
                  .getActiveMotionDetectorOfBoard(board.id!) ??
              [];
          for (var motion in motions) {
            if (motion.deviceId == 0) {
              str += '0';
            } else {
              Map<String, dynamic>? device =
                  await getDeviceDataFromScenario(scenarioId, motion.deviceId!);
              if (device == null) {
                str += '0';
              } else {
                str += device['status']['is_on'];
              }
            }
          }
        }
        break;
      case 2:
        {
          List<Relay1TimeEntity> relays = await DatabaseHelper.instance
                  .getActiveRelay1TimeOfBoard(board.id!) ??
              [];
          for (var relay in relays) {
            if (relay.deviceId == 0) {
              str += '0';
            } else {
              Map<String, dynamic>? device =
                  await getDeviceDataFromScenario(scenarioId, relay.deviceId);
              if (device == null) {
                str += '0';
              } else {
                str += device['status']['is_on'];
              }
            }
          }
        }
        break;
      case 4:
        {
          List<DimmerEntity> dimmers =
              await DatabaseHelper.instance.getActiveDimmerOfBoard(board.id!) ??
                  [];
          for (var dimmer in dimmers) {
            if (dimmer.deviceId == 0) {
              str += '000';
            } else {
              Map<String, dynamic>? device =
                  await getDeviceDataFromScenario(scenarioId, dimmer.deviceId!);
              if (device == null) {
                str += '000';
              } else {
                str += (device['status']['is_on'] + device['status']['value']);
              }
            }
          }
        }
        break;
    }
    return str;
  }

  Future<String> getSensorBoardsFromSensorList(
      List<int> sensorDetectorIds, String sensorTblName) async {
    List<SensorDetectionWithDevice> sensors = await SensorSetterHelperRepo
        .instance
        .getSensorsFromSensorTypeModelTbl(sensorDetectorIds, sensorTblName);
    String str = '';
    for (var sensor in sensors) {
      str += (await DatabaseHelper.instance
              .getBoardById(sensor.sensorDetectionEntity.boardId!))!
          .uniqueID!
          .addLeadingZeros(2);
    }
    return str;
  }

  Future<String> getStringDevice(DeviceModelEntity deviceModelEntity) async {
    Database db = await DatabaseHelper.instance.database;
    String tableName = await DatabaseHelper.instance
        .getTableDeviceKind(deviceModelEntity.deviceKindId);
    var device = (await db.query(tableName,
            whereArgs: [deviceModelEntity.deviceKindIdId, 1],
            where: 'id=? and active=?'))
        .first;
    Map<String, dynamic> device1 = Map.of(device);
    int boardId = device1['board_id'];
    BoardsModelEntity? board =
        await DatabaseHelper.instance.getBoardById(boardId);
    int uniqueId = device1['unique_id'];
    return board!.boardType!.addLeadingZeros(2) +
        board.uniqueID!.addLeadingZeros(2) +
        uniqueId.addLeadingZeros(2);
  }

  Future<bool?> queryIsRun({required int sendCode}) async {
    //debugPrint('sendCode:' + sendCode.toString());
    SmsEntity? smsEntity = await getSMSEntity(id: sendCode);
    if (smsEntity != null) {
      /*debugPrint('smsEntity:' + smsEntity.toJson().toString());
      debugPrint('smsEntity-RunQuery:' + smsEntity.runQuery.toString());*/
      return smsEntity.runQuery;
    } else {
      //debugPrint('smsEntity Null');
      return null;
    }
  }

  Future<bool> updateSensors(
      {required int sensorBoardUnique, required List<int> sensorsVal}) async {
    bool result = true;
//    Database db = await DatabaseHelper.instance.database;
    BoardsModelEntity? boardsModelEntity = await getBoardByBoardUniqueId(
        boardTypeName: 'Sensors', uniqueId: sensorBoardUnique);
    if (boardsModelEntity == null) {
      //debugPrint('boardsModel Empty...');
      result = result && false;
    } else {
      //debugPrint('boardsModel:' + boardsModelEntity.toJson().toString());
      for (int k = 0; k < sensorsVal.length; k++) {
        SensorDetectionEntity? sensorDetectionEntity = await getSensorFormTbl(
            boardId: boardsModelEntity.id!,
            tblName: AppConstants.sensorDeviceKinds[k]);
        if (sensorDetectionEntity != null) {
          sensorDetectionEntity.value = sensorsVal[k];
          sensorDetectionEntity.updatedAt =
              DateTime.now().millisecondsSinceEpoch;
          sensorDetectionEntity.active = true;
          result = result &&
              await updateSensorValue(
                  tblName: AppConstants.sensorDeviceKinds[k],
                  sensorDetectionEntity: sensorDetectionEntity);
        }
      }
    }
    return result;
  }

  Future<SensorDetectionEntity?> getSensorFormTbl(
      {required int boardId, required String tblName}) async {
    Database db = await DatabaseHelper.instance.database;
    var sensor = await db.query(tblName,
        whereArgs: [boardId, 1], where: 'board_id=? and active=?');
    return sensor.isNotEmpty
        ? sensor.map((e) => SensorDetectionEntity.fromJson(e)).toList().first
        : null;
  }

  Future<bool> updateSensorValue(
      {required String tblName,
      required SensorDetectionEntity sensorDetectionEntity}) async {
    Database db = await DatabaseHelper.instance.database;
    return (await db.update(tblName, sensorDetectionEntity.toJson(),
            where: 'id=?', whereArgs: [sensorDetectionEntity.id])) >
        0;
  }

  Future<BoardsModelEntity?> getBoardByBoardUniqueId(
      {required String boardTypeName, required int uniqueId}) async {
    BoardTypeEntity? boardTypeEntity =
        await getBoardTypeByStringBoardTypeName(boardTypeName: boardTypeName);
    if (boardTypeEntity != null) {
      return getBoardModelByBoardTypeIdAndUniqueId(
          boardTypeId: boardTypeEntity.id!, uniqueId: uniqueId);
    }
    return null;
  }

  Future<BoardsModelEntity?> getBoardModelByBoardTypeIdAndUniqueId(
      {required int boardTypeId, required int uniqueId}) async {
    Database db = await DatabaseHelper.instance.database;
    var boards = await db.query(AppTableNames.boardsTbl,
        where: 'board_type=? and unique_id=? and active=?',
        whereArgs: [boardTypeId, uniqueId, 1]);
    return boards.isNotEmpty
        ? boards.map((e) => BoardsModelEntity.fromJson(e)).toList().first
        : null;
  }

  Future<BoardTypeEntity?> getBoardTypeByStringBoardTypeName(
      {required String boardTypeName}) async {
    Database db = await DatabaseHelper.instance.database;
    var boardTypes = await db.query(AppTableNames.boardTypeTbl,
        whereArgs: [boardTypeName, 1], where: 'board_type_name=? and active=?');
    return boardTypes.isNotEmpty
        ? boardTypes.map((e) => BoardTypeEntity.fromJson(e)).toList().first
        : null;
  }

  Future<bool> updateSettingOfGsm(
      {required int gsmBoardUnique, required List<bool> settingVal}) async {
    bool result = true;
//    Database db = await DatabaseHelper.instance.database;
    BoardsModelEntity? boardsModelEntity = await getBoardByBoardUniqueId(
        boardTypeName: 'TSH-2022', uniqueId: gsmBoardUnique);
    if (boardsModelEntity == null) {
      //debugPrint('boardsModel Empty...');
      result = result && false;
    } else {
      //debugPrint('boardsModel:' + boardsModelEntity.toJson().toString());
      for (int k = 0; k < settingVal.length; k++) {
        List<SettingEntity> settingEntity = await getSettingsFormTbl(
            boardId: boardsModelEntity.id!, tblName: AppTableNames.settingsTbl);
        if (settingEntity.isNotEmpty) {
          for (int l = 0; l < settingEntity.length; l++) {
            settingEntity[l].value = settingVal[l];
            settingEntity[l].updatedAt = DateTime.now().millisecondsSinceEpoch;
            settingEntity[l].active = true;
            result = result &&
                await updateGsmSettingValue(
                    tblName: AppTableNames.settingsTbl,
                    settingEntity: settingEntity[l]);
          }
        }
      }
    }
    return result;
  }

  Future<List<SettingEntity>> getSettingsFormTbl(
      {required int boardId, required String tblName}) async {
    Database db = await DatabaseHelper.instance.database;
    var sensor = await db.query(tblName,
        whereArgs: [boardId, 1], where: 'board_id=? and active=?');
    return sensor.map((e) => SettingEntity.fromJson(e)).toList();
  }

  Future<bool> updateGsmSettingValue(
      {required String tblName, required SettingEntity settingEntity}) async {
    Database db = await DatabaseHelper.instance.database;
    return (await db.update(tblName, settingEntity.toJson(),
            where: 'id=?', whereArgs: [settingEntity.id])) >
        0;
  }

  Future<bool> updateRelay3TimeOfGsm(
      {required int gsmBoardUnique,
      required Relay3TimeEntity relay3time,
      required int relayUniqueId}) async {
    bool result = true;
//    Database db = await DatabaseHelper.instance.database;
    BoardsModelEntity? boardsModelEntity = await getBoardByBoardUniqueId(
        boardTypeName: 'TSH-2022', uniqueId: gsmBoardUnique);
    if (boardsModelEntity == null) {
      //debugPrint('boardsModel Empty...');
      result = result && false;
    } else {
      //debugPrint('boardsModel:' + boardsModelEntity.toJson().toString());
      Relay3TimeEntity? relay3timeEntity = await getRelay3TimeFormTbl(
          relayUniqueId: relayUniqueId,
          boardId: boardsModelEntity.id!,
          tblName: AppTableNames.relay3TimesTbl);
      if (relay3timeEntity != null) {
        relay3timeEntity.isOn = relay3time.isOn;
        relay3timeEntity.active = true;
        relay3timeEntity.updatedAt = DateTime.now().millisecondsSinceEpoch;
        relay3timeEntity.time1 = relay3time.time1;
        relay3timeEntity.time2 = relay3time.time2;
        relay3timeEntity.time3 = relay3time.time3;
        result = result &&
            await updateRelay3TimeValue(
                tblName: AppTableNames.relay3TimesTbl,
                relay3TEntity: relay3timeEntity);
      }
    }
    return result;
  }

  Future<Relay3TimeEntity?> getRelay3TimeFormTbl(
      {required int boardId,
      required String tblName,
      required int relayUniqueId}) async {
    Database db = await DatabaseHelper.instance.database;
    var relays = await db.query(tblName,
        whereArgs: [boardId, 1, relayUniqueId],
        where: 'board_id=? and active=? and unique_id=?');
    return relays.map((e) => Relay3TimeEntity.fromJson(e)).toList().first;
  }

  Future<bool> updateRelay3TimeValue(
      {required String tblName,
      required Relay3TimeEntity relay3TEntity}) async {
    Database db = await DatabaseHelper.instance.database;
    return (await db.update(tblName, relay3TEntity.toJson(),
            where: 'id=?', whereArgs: [relay3TEntity.id])) >
        0;
  }

  Future<bool> updateRelay1Time(
      {required int boardUnique,
      required Relay1TimeEntity relay1time,
      required int relayUniqueId}) async {
    bool result = true;
//    Database db = await DatabaseHelper.instance.database;
    BoardsModelEntity? boardsModelEntity = await getBoardByBoardUniqueId(
        boardTypeName: 'TSH-6012', uniqueId: boardUnique);
    if (boardsModelEntity == null) {
      //debugPrint('boardsModel Empty...');
      result = result && false;
    } else {
      debugPrint('boardsModel:${boardsModelEntity.toJson()}');
      Relay1TimeEntity? relay1timeEntity = await getRelay1TimeFormTbl(
          relayUniqueId: relayUniqueId,
          boardId: boardsModelEntity.id!,
          tblName: AppTableNames.relay1TimesTbl);
      if (relay1timeEntity != null) {
        debugPrint('relayOriginal:${relay1timeEntity.toJson()}');
        relay1timeEntity.isOn = relay1time.isOn;
        relay1timeEntity.active = true;
        relay1timeEntity.updatedAt = DateTime.now().millisecondsSinceEpoch;
        relay1timeEntity.time1 = relay1time.time1;
        result = result &&
            await updateRelay1TimeValue(
                tblName: AppTableNames.relay1TimesTbl,
                relay1TEntity: relay1timeEntity);
      }
    }
    return result;
  }

  Future<Relay1TimeEntity?> getRelay1TimeFormTbl(
      {required int boardId,
      required String tblName,
      required int relayUniqueId}) async {
    Database db = await DatabaseHelper.instance.database;
    var relays = await db.query(tblName,
        whereArgs: [boardId, 1, relayUniqueId],
        where: 'board_id=? and active=? and unique_id=?');
    return relays.map((e) => Relay1TimeEntity.fromJson(e)).toList().first;
  }

  Future<bool> updateRelay1TimeValue(
      {required String tblName,
      required Relay1TimeEntity relay1TEntity}) async {
    Database db = await DatabaseHelper.instance.database;
    return (await db.update(tblName, relay1TEntity.toJson(),
            where: 'id=?', whereArgs: [relay1TEntity.id])) >
        0;
  }

  Future<bool> updateMotionDetectorsOfGsm(
      {required int gsmBoardUnique,
      required List<bool> motionDetectorsVal}) async {
    bool result = true;
//    Database db = await DatabaseHelper.instance.database;
    BoardsModelEntity? boardsModelEntity = await getBoardByBoardUniqueId(
        boardTypeName: 'TSH-2022', uniqueId: gsmBoardUnique);
    if (boardsModelEntity == null) {
      //debugPrint('boardsModel Empty...');
      result = result && false;
    } else {
      //debugPrint('boardsModel:' + boardsModelEntity.toJson().toString());
      for (int k = 0; k < motionDetectorsVal.length; k++) {
        List<MotionDetectorEntity> motionEntities = await getMotionsFormTbl(
            boardId: boardsModelEntity.id!,
            tblName: AppTableNames.motionDetectorTbl);
        if (motionEntities.isNotEmpty) {
          for (int l = 0; l < motionEntities.length; l++) {
            motionEntities[l].isOn = motionDetectorsVal[l];
            motionEntities[l].updatedAt = DateTime.now().millisecondsSinceEpoch;
            motionEntities[l].active = true;
            result = result &&
                await updateGsmMotionsValue(
                    tblName: AppTableNames.motionDetectorTbl,
                    motionDetectorEntity: motionEntities[l]);
          }
        }
      }
    }
    return result;
  }

  Future<List<MotionDetectorEntity>> getMotionsFormTbl(
      {required int boardId, required String tblName}) async {
    Database db = await DatabaseHelper.instance.database;
    var motions = await db.query(tblName,
        whereArgs: [boardId, 1], where: 'board_id=? and active=?');
    return motions.map((e) => MotionDetectorEntity.fromJson(e)).toList();
  }

  Future<bool> updateGsmMotionsValue(
      {required String tblName,
      required MotionDetectorEntity motionDetectorEntity}) async {
    Database db = await DatabaseHelper.instance.database;
    return (await db.update(tblName, motionDetectorEntity.toJson(),
            where: 'id=?', whereArgs: [motionDetectorEntity.id])) >
        0;
  }

  Future<bool> updateContacts(
      {required int gsmBoardUnique, required List<String> contactsVal}) async {
    bool result = true;
//    Database db = await DatabaseHelper.instance.database;
    BoardsModelEntity? boardsModelEntity = await getBoardByBoardUniqueId(
        boardTypeName: 'TSH-2022', uniqueId: gsmBoardUnique);
    if (boardsModelEntity == null) {
      //debugPrint('boardsModel Empty...');
      result = result && false;
    } else {
      //debugPrint('boardsModel:' + boardsModelEntity.toJson().toString());
      for (int k = 0; k < contactsVal.length; k++) {
        List<SmsContactEntity> contactEntities = await getContactsFromTbl(
            boardId: boardsModelEntity.id!,
            tblName: AppTableNames.smsContactsTbl);
        if (contactEntities.isNotEmpty) {
          for (int l = 0; l < contactEntities.length; l++) {
            if (MyPhoneNumber.fromJson(
                            jsonDecode(contactEntities[l].phoneNumber ?? ''))
                        .number !=
                    contactsVal[l] &&
                contactsVal[l] != '0000000000') {
              contactEntities[l].phoneNumber = jsonEncode(MyPhoneNumber(
                      number: contactsVal[l],
                      countryISOCode: AppConstants.defaultIRCountryISOCode,
                      countryCode: AppConstants.defaultIRCountryCode)
                  .toJson());
              contactEntities[l].name = 'un_known'.tr;
            }
            contactEntities[l].updatedAt =
                DateTime.now().millisecondsSinceEpoch;
            contactEntities[l].active = true;
            result = result &&
                await updateGsmContactsValue(
                    tblName: AppTableNames.smsContactsTbl,
                    smsContactEntity: contactEntities[l]);
          }
        }
      }
    }
    return result;
  }

  Future<List<SmsContactEntity>> getContactsFromTbl(
      {required int boardId, required String tblName}) async {
    Database db = await DatabaseHelper.instance.database;
    var contacts = await db.query(tblName,
        whereArgs: [boardId, 1], where: 'board_id=? and active=?');
    return contacts.map((e) => SmsContactEntity.fromJson(e)).toList();
  }

  Future<bool> updateGsmContactsValue(
      {required String tblName,
      required SmsContactEntity smsContactEntity}) async {
    Database db = await DatabaseHelper.instance.database;
    return (await db.update(tblName, smsContactEntity.toJson(),
            where: 'id=?', whereArgs: [smsContactEntity.id])) >
        0;
  }

  Future<bool> updateDimmer(
      {required int dimmerBoardUnique, required DimmerEntity dimmer}) async {
    bool result = true;
//    Database db = await DatabaseHelper.instance.database;
    BoardsModelEntity? boardsModelEntity = await getBoardByBoardUniqueId(
        boardTypeName: 'Dimmer', uniqueId: dimmerBoardUnique);
    if (boardsModelEntity == null) {
      //debugPrint('boardsModel Empty...');
      result = result && false;
    } else {
      //debugPrint('boardsModel:' + boardsModelEntity.toJson().toString());
      DimmerEntity dimmerEntity = await getDimmersFromTbl(
          boardId: boardsModelEntity.id!, tblName: AppTableNames.dimmerTbl);
      dimmerEntity.isOn = dimmer.isOn;
      dimmerEntity.value = dimmer.value;
      dimmerEntity.updatedAt = DateTime.now().millisecondsSinceEpoch;
      dimmerEntity.active = true;
      result = result &
          await updateDimmerValue(
              tblName: AppTableNames.dimmerTbl, dimmerEntity: dimmerEntity);
    }
    return result;
  }

  Future<DimmerEntity> getDimmersFromTbl(
      {required int boardId, required String tblName}) async {
    Database db = await DatabaseHelper.instance.database;
    var dimmers = await db.query(tblName,
        whereArgs: [boardId, 1], where: 'board_id=? and active=?');
    return dimmers.map((e) => DimmerEntity.fromJson(e)).toList().first;
  }

  Future<bool> updateDimmerValue(
      {required String tblName, required DimmerEntity dimmerEntity}) async {
    Database db = await DatabaseHelper.instance.database;
    return (await db.update(tblName, dimmerEntity.toJson(),
            where: 'id=?', whereArgs: [dimmerEntity.id])) >
        0;
  }

  Future<bool> updateContactNull() async {
    Database db = await DatabaseHelper.instance.database;
    var contacts = await db.query(AppTableNames.smsContactsTbl);
    List<SmsContactEntity> smsContacts =
        contacts.map((e) => SmsContactEntity.fromJson(e)).toList();
    for (SmsContactEntity enter in smsContacts) {
      enter.phoneNumber = jsonEncode(
          MyPhoneNumber(number: '', countryISOCode: 'IR', countryCode: '+98')
              .toJson());
      await db.update(AppTableNames.smsContactsTbl, enter.toJson(),
          where: 'id=?', whereArgs: [enter.id]);
    }
    return true;
  }
}
