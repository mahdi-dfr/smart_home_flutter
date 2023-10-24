import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:turkeysh_smart_home/Helpers/database_helper.dart';
import 'package:turkeysh_smart_home/Helpers/setting_helper_repo.dart';
import 'package:turkeysh_smart_home/Helpers/sms_helper_repo.dart';
import 'package:turkeysh_smart_home/Utils/app_constants.dart';
import 'package:turkeysh_smart_home/Utils/app_sms_functions.dart';
import 'package:turkeysh_smart_home/Utils/app_tables_names.dart';
import 'package:turkeysh_smart_home/Utils/common_functions.dart';
import 'package:turkeysh_smart_home/Views/base/custom_snackbar.dart';
import 'package:turkeysh_smart_home/data/model/body/phone_number.dart';
import 'package:turkeysh_smart_home/data/model/db_models/boards_model_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/device_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/setting_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/sms_contact_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/sms_login_entity.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/dimmer_with_device.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/motion_detector_with_device.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/my_time.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/relay_1_time_with_device.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/relay_3_time_with_device.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/sensor_setter_with_device.dart';
import 'package:turkeysh_smart_home/extensions/int_ext.dart';

class SMSFunctions {
  SMSFunctions._privateConstructor();

  static final SMSFunctions instance = SMSFunctions._privateConstructor();

  Future<bool> createAndSendSMSText(
      {required String function,
      required List<String?> inputs,
      required String pass,
      required String phoneNumber,
      required int sendCode}) async {
    String stringText =
        '${AppSMSCoding.beginSMSChar}$sendCode${AppSMSCoding.middleSMSChar}$pass${AppSMSCoding.middleSMSChar}$function';
    for (var str in inputs) {
      if (str != null) {
        stringText += '${AppSMSCoding.middleSMSChar}$str';
      }
    }
    stringText = stringText + AppSMSCoding.endSMSChar;
    debugPrint('sms:$stringText');
    bool result = await SMSHelperRepo.instance
        .updateSMSContent(id: sendCode, smsContent: stringText);
    String number =
        MyPhoneNumber.fromJson(jsonDecode(phoneNumber)).completeNumber;
    return result
        ? (await CommonFunctions.sendSMSToBoard(stringText, number))
        : false;
  }

/*  //static const String onOff1RelayNoTime = 'A1';
  Future<bool> setOnOffRelayNoTime(
      {required Relay1TimeWithDevice relay1timeWithDevice}) async {
    String phoneNumber;
    BoardsModelEntity? gsmBoard = await SMSHelperRepo.instance
        .getGSMBoardOfBoard(
            boardId: relay1timeWithDevice.relay1TimeEntity.boardId);
    if (gsmBoard == null) {
      return false;
    } else {
      SmsLoginEntity? smsLoginEntity =
          await SettingHelperRepo.instance.getSMSLogin(gsmBoard.id!);
      if (smsLoginEntity == null) {
        return false;
      } else {
        if (smsLoginEntity.number == null || smsLoginEntity.number == '') {
          showCustomSnackBar('gsm_board_has_not_number'.tr);
          return '';
        }
        phoneNumber = smsLoginEntity.number!;
        String query = 'UPDATE ${AppTableNames.relayNoTimeTbl}'
            ' SET is_on = ${relay1timeWithDevice.relay1TimeEntity.isOn! ? 1 : 0}'
            ' WHERE id=${relay1timeWithDevice.relay1TimeEntity.id};';
        int sendCode = await SMSHelperRepo.instance.insertSmsAndCode(
            phoneNumber: phoneNumber, gsmBoard: gsmBoard, query: [query]);
        bool result = await createAndSendSMSText(
            function: AppSMSCoding.onOff1RelayNoTime,
            inputs: [
              relay1timeWithDevice.relay1TimeEntity.boardId.toString().length <
                      2
                  ? '0' +
                      relay1timeWithDevice.relay1TimeEntity.boardId.toString()
                  : relay1timeWithDevice.relay1TimeEntity.boardId.toString(),
              relay1timeWithDevice.relay1TimeEntity.uniqueId.toString(),
              relay1timeWithDevice.relay1TimeEntity.isOn! ? '1' : '0'
            ],
            pass: smsLoginEntity.password!,
            phoneNumber: phoneNumber,
            sendCode: sendCode);
        await SMSHelperRepo.instance.updateSend(id: sendCode, send: true);
        return result;
      }
    }
  }*/
//static const String onOff1BoardRelay = 'A0';
  Future<bool> setOnOff1BoardRelay(
      {required List<Relay1TimeWithDevice> relay1TimeWithDevices}) async {
    String phoneNumber;
    BoardsModelEntity? gsmBoard = await SMSHelperRepo.instance
        .getGSMBoardOfBoard(
            boardId: relay1TimeWithDevices[0].relay1TimeEntity.boardId);
    if (gsmBoard == null) {
      return false;
    } else {
      SmsLoginEntity? smsLoginEntity =
          await SettingHelperRepo.instance.getSMSLogin(gsmBoard.id!);
      if (smsLoginEntity == null) {
        return false;
      } else {
        if (!checkNumber(smsLoginEntity.number)) {
          showCustomSnackBar('gsm_board_has_not_number'.tr);
          return false;
        }
        phoneNumber = smsLoginEntity.number!;
        List<String> query = [];
        for (int i = 0; i < relay1TimeWithDevices.length; i++) {
          query.add('UPDATE ${AppTableNames.relay1TimesTbl}'
              ' SET is_on = ${relay1TimeWithDevices[i].relay1TimeEntity.isOn! ? 1 : 0}'
              ' WHERE id=${relay1TimeWithDevices[i].relay1TimeEntity.id};');
        }
        int sendCode = await SMSHelperRepo.instance.insertSmsAndCode(
            phoneNumber: phoneNumber, gsmBoard: gsmBoard, query: query);
        bool result = await createAndSendSMSText(
            function: AppSMSCoding.onOff1BoardRelay,
            inputs: [
              (await DatabaseHelper.instance.getBoardById(
                      relay1TimeWithDevices[0].relay1TimeEntity.boardId))!
                  .uniqueID!
                  .addLeadingZeros(2),
              getBoardString(relay1TimeWithDevices)
            ],
            pass: smsLoginEntity.password!,
            phoneNumber: phoneNumber,
            sendCode: sendCode);
        if (result) {
          await SMSHelperRepo.instance.updateSend(id: sendCode, send: true);
        }
        return result;
      }
    }
  }

  String getBoardString(List<Relay1TimeWithDevice> relays) {
    String str = '';
    for (var relay in relays) {
      str += relay.relay1TimeEntity.isOn! ? '1' : '0';
    }
    return str;
  }

//static const String set3TimeRelay = 'A3';
  Future<String> set3TimeRelayOnBoard(
      {required Relay3TimeWithDevice relay3timeWithDevice}) async {
    String phoneNumber;
    BoardsModelEntity? gsmBoard = await SMSHelperRepo.instance
        .getGSMBoardOfBoard(
            boardId: relay3timeWithDevice.relay3timeEntity.boardId);
    if (gsmBoard == null) {
      return '';
    } else {
      SmsLoginEntity? smsLoginEntity =
          await SettingHelperRepo.instance.getSMSLogin(gsmBoard.id!);
      if (smsLoginEntity == null) {
        return '';
      } else {
        if (!checkNumber(smsLoginEntity.number)) {
          showCustomSnackBar('gsm_board_has_not_number'.tr);
          return '';
        }
        phoneNumber = smsLoginEntity.number!;
        String time1 =
            jsonEncode(relay3timeWithDevice.relay3timeEntity.time1!.toJson());
        String time2 =
            jsonEncode(relay3timeWithDevice.relay3timeEntity.time2!.toJson());
        String time3 =
            jsonEncode(relay3timeWithDevice.relay3timeEntity.time3!.toJson());
        String query = "UPDATE ${AppTableNames.relay3TimesTbl} "
            " SET is_on = ${relay3timeWithDevice.relay3timeEntity.isOn! ? 1 : 0} , time1='$time1', time2='$time2', time3='$time3' "
            " WHERE id=${relay3timeWithDevice.relay3timeEntity.id};";
        int sendCode = await SMSHelperRepo.instance.insertSmsAndCode(
            phoneNumber: phoneNumber, gsmBoard: gsmBoard, query: [query]);
        bool result = await createAndSendSMSText(
            function: AppSMSCoding.set3TimeRelay,
            inputs: [
              (await DatabaseHelper.instance.getBoardById(
                      relay3timeWithDevice.relay3timeEntity.boardId))!
                  .uniqueID!
                  .addLeadingZeros(2),
              relay3timeWithDevice.relay3timeEntity.uniqueId!
                  .addLeadingZeros(2),
              relay3timeWithDevice.relay3timeEntity.isOn! ? '1' : '0',
              getStringTimes(relay3timeWithDevice.relay3timeEntity.time1),
              getStringTimes(relay3timeWithDevice.relay3timeEntity.time2),
              getStringTimes(relay3timeWithDevice.relay3timeEntity.time3),
            ],
            pass: smsLoginEntity.password!,
            phoneNumber: phoneNumber,
            sendCode: sendCode);
        if (result) {
          await SMSHelperRepo.instance.updateSend(id: sendCode, send: true);
        }
        return sendCode.toString();
      }
    }
  }

  String getStringTimes(MyTime? time) {
    return (time ?? MyTime(days: [])).convertTimeForSMS();
  }

//static const String set1TimeRelay = 'A2';
  Future<String> set1TimeRelayOnBoard(
      {required Relay1TimeWithDevice relay1TimeWithDevice}) async {
    String phoneNumber;
    BoardsModelEntity? gsmBoard = await SMSHelperRepo.instance
        .getGSMBoardOfBoard(
            boardId: relay1TimeWithDevice.relay1TimeEntity.boardId);
    if (gsmBoard == null) {
      return '';
    } else {
      SmsLoginEntity? smsLoginEntity =
          await SettingHelperRepo.instance.getSMSLogin(gsmBoard.id!);
      if (smsLoginEntity == null) {
        return '';
      } else {
        if (!checkNumber(smsLoginEntity.number)) {
          showCustomSnackBar('gsm_board_has_not_number'.tr);
          return '';
        }
        phoneNumber = smsLoginEntity.number!;
        String time1 =
            jsonEncode(relay1TimeWithDevice.relay1TimeEntity.time1!.toJson());
        String query = 'UPDATE ${AppTableNames.relay1TimesTbl}'
            " SET is_on = ${relay1TimeWithDevice.relay1TimeEntity.isOn! ? 1 : 0} , time1='$time1'   "
            ' WHERE id=${relay1TimeWithDevice.relay1TimeEntity.id};';
        int sendCode = await SMSHelperRepo.instance.insertSmsAndCode(
            phoneNumber: phoneNumber, gsmBoard: gsmBoard, query: [query]);
        bool result = await createAndSendSMSText(
            function: AppSMSCoding.set1TimeRelay,
            inputs: [
              (await DatabaseHelper.instance.getBoardById(
                      relay1TimeWithDevice.relay1TimeEntity.boardId))!
                  .uniqueID!
                  .addLeadingZeros(2),
              relay1TimeWithDevice.relay1TimeEntity.uniqueId!
                  .addLeadingZeros(2),
              relay1TimeWithDevice.relay1TimeEntity.isOn! ? '1' : '0',
              getStringTimes(relay1TimeWithDevice.relay1TimeEntity.time1),
            ],
            pass: smsLoginEntity.password!,
            phoneNumber: phoneNumber,
            sendCode: sendCode);
        if (result) {
          await SMSHelperRepo.instance.updateSend(id: sendCode, send: true);
        }
        return sendCode.toString();
      }
    }
  }

  Future<String> setActionToBoard(
      {required int deviceKindId,
      required int devTypeIdId,
      required int boardId,
      required int nodeUniqueId,
      required bool onOff}) async {
    String phoneNumber;
    BoardsModelEntity? gsmBoard =
        await SMSHelperRepo.instance.getGSMBoardOfBoard(boardId: boardId);
    if (gsmBoard == null) {
      return '';
    } else {
      SmsLoginEntity? smsLoginEntity =
          await SettingHelperRepo.instance.getSMSLogin(gsmBoard.id!);
      if (smsLoginEntity == null) {
        return '';
      } else {
        if (!checkNumber(smsLoginEntity.number)) {
          showCustomSnackBar('gsm_board_has_not_number'.tr);
          return '';
        }
        phoneNumber = smsLoginEntity.number!;
        String devTypeTblName =
            await DatabaseHelper.instance.getTableDeviceKind(deviceKindId);
        String query = 'UPDATE $devTypeTblName'
            " SET is_on = ${onOff ? 1 : 0} "
            ' WHERE id=$devTypeIdId;';
        BoardsModelEntity? boardsModelEntity =
            await DatabaseHelper.instance.getBoardById(boardId);
        if (boardsModelEntity == null) {
          return '';
        }
        int sendCode = await SMSHelperRepo.instance.insertSmsAndCode(
            phoneNumber: phoneNumber, gsmBoard: gsmBoard, query: [query]);
        bool result = await createAndSendSMSText(
            function: AppSMSCoding.setActionToBoard,
            inputs: [
              deviceKindId.addLeadingZeros(2),
              boardsModelEntity.uniqueID!.addLeadingZeros(2),
              nodeUniqueId.addLeadingZeros(2),
              onOff ? '1' : '0',
            ],
            pass: smsLoginEntity.password!,
            phoneNumber: phoneNumber,
            sendCode: sendCode);
        if (result) {
          await SMSHelperRepo.instance.updateSend(id: sendCode, send: true);
        }
        return sendCode.toString();
      }
    }
  }

//static const String onOffMotionDetectors = 'B0';
  Future<bool> setOnOffMotionDetectorsAll(
      {required List<MotionDetectorWithDevice>
          motionDetectorsWithDevice}) async {
    String phoneNumber;
    BoardsModelEntity? gsmBoard = await SMSHelperRepo.instance
        .getGSMBoardOfBoard(
            boardId:
                motionDetectorsWithDevice[0].motionDetectorEntity.boardId!);
    if (gsmBoard == null) {
      return false;
    } else {
      SmsLoginEntity? smsLoginEntity =
          await SettingHelperRepo.instance.getSMSLogin(gsmBoard.id!);
      if (smsLoginEntity == null) {
        return false;
      } else {
        //debugPrint('number:' + smsLoginEntity.number.toString());
        if (!checkNumber(smsLoginEntity.number)) {
          showCustomSnackBar('gsm_board_has_not_number'.tr);
          return false;
        }
        phoneNumber = smsLoginEntity.number!;
        List<String> query = [];
        for (int i = 0; i < motionDetectorsWithDevice.length; i++) {
          query.add('UPDATE ${AppTableNames.motionDetectorTbl}'
              ' SET is_on = ${motionDetectorsWithDevice[i].motionDetectorEntity.isOn! ? 1 : 0}'
              ' WHERE id=${motionDetectorsWithDevice[i].motionDetectorEntity.id};');
        }
        int sendCode = await SMSHelperRepo.instance.insertSmsAndCode(
            phoneNumber: phoneNumber, gsmBoard: gsmBoard, query: query);
        bool result = await createAndSendSMSText(
            function: AppSMSCoding.onOffMotionDetectors,
            inputs: [
              (await DatabaseHelper.instance.getBoardById(
                      motionDetectorsWithDevice[0]
                          .motionDetectorEntity
                          .boardId!))!
                  .uniqueID!
                  .addLeadingZeros(2),
              getMotionDetectorsString(motionDetectorsWithDevice)
            ],
            pass: smsLoginEntity.password!,
            phoneNumber: phoneNumber,
            sendCode: sendCode);
        if (result) {
          await SMSHelperRepo.instance.updateSend(id: sendCode, send: true);
        }
        return result;
      }
    }
  }

  String getMotionDetectorsString(List<MotionDetectorWithDevice> motions) {
    String str = '';
    for (var motion in motions) {
      str += motion.motionDetectorEntity.isOn! ? '1' : '0';
    }
    return str;
  }

//static const String onOffMotionDetector = 'B1';
  Future<String> setOnOffMotionDetector(
      {required MotionDetectorWithDevice motionDetectorWithDevice}) async {
    String phoneNumber;
    BoardsModelEntity? gsmBoard = await SMSHelperRepo.instance
        .getGSMBoardOfBoard(
            boardId: motionDetectorWithDevice.motionDetectorEntity.boardId!);
    if (gsmBoard == null) {
      return '';
    } else {
      SmsLoginEntity? smsLoginEntity =
          await SettingHelperRepo.instance.getSMSLogin(gsmBoard.id!);
      if (smsLoginEntity == null) {
        return '';
      } else {
        if (!checkNumber(smsLoginEntity.number)) {
          showCustomSnackBar('gsm_board_has_not_number'.tr);
          return '';
        }
        phoneNumber = smsLoginEntity.number!;
        String query = 'UPDATE ${AppTableNames.motionDetectorTbl}'
            ' SET is_on = ${motionDetectorWithDevice.motionDetectorEntity.isOn! ? 1 : 0}'
            ' WHERE id=${motionDetectorWithDevice.motionDetectorEntity.id};';
        int sendCode = await SMSHelperRepo.instance.insertSmsAndCode(
            phoneNumber: phoneNumber, gsmBoard: gsmBoard, query: [query]);
        bool result = await createAndSendSMSText(
            function: AppSMSCoding.onOffMotionDetector,
            inputs: [
              (await DatabaseHelper.instance.getBoardById(
                      motionDetectorWithDevice.motionDetectorEntity.boardId!))!
                  .uniqueID!
                  .addLeadingZeros(2),
              motionDetectorWithDevice.motionDetectorEntity.uniqueId!
                  .addLeadingZeros(2),
              motionDetectorWithDevice.motionDetectorEntity.isOn! ? '1' : '0'
            ],
            pass: smsLoginEntity.password!,
            phoneNumber: phoneNumber,
            sendCode: sendCode);
        if (result) {
          await SMSHelperRepo.instance.updateSend(id: sendCode, send: true);
        }
        return sendCode.toString();
      }
    }
  }

//static const String setDimmerOnOffPercent = 'C1';
  Future<String> setOnOffDimmerPercent(
      {required DimmerWithDevice dimmerWithDevice}) async {
    String phoneNumber;
    BoardsModelEntity? gsmBoard = await SMSHelperRepo.instance
        .getGSMBoardOfBoard(boardId: dimmerWithDevice.dimmerEntity.boardId!);
    if (gsmBoard == null) {
      return '';
    } else {
      SmsLoginEntity? smsLoginEntity =
          await SettingHelperRepo.instance.getSMSLogin(gsmBoard.id!);
      if (smsLoginEntity == null) {
        return '';
      } else {
        if (!checkNumber(smsLoginEntity.number)) {
          showCustomSnackBar('gsm_board_has_not_number'.tr);
          return '';
        }
        phoneNumber = smsLoginEntity.number!;
        String query = 'UPDATE ${AppTableNames.dimmerTbl}'
            ' SET is_on = ${dimmerWithDevice.dimmerEntity.isOn! ? 1 : 0} , value=${dimmerWithDevice.dimmerEntity.value}'
            ' WHERE id=${dimmerWithDevice.dimmerEntity.id};';
        int sendCode = await SMSHelperRepo.instance.insertSmsAndCode(
            phoneNumber: phoneNumber, gsmBoard: gsmBoard, query: [query]);
        bool result = await createAndSendSMSText(
            function: AppSMSCoding.setDimmerOnOffPercent,
            inputs: [
              (await DatabaseHelper.instance
                      .getBoardById(dimmerWithDevice.dimmerEntity.boardId!))!
                  .uniqueID!
                  .addLeadingZeros(2),
              dimmerWithDevice.dimmerEntity.uniqueId!.addLeadingZeros(2),
              dimmerWithDevice.dimmerEntity.isOn! ? '1' : '0',
              dimmerWithDevice.dimmerEntity.value!.addLeadingZeros(3)
            ],
            pass: smsLoginEntity.password!,
            phoneNumber: phoneNumber,
            sendCode: sendCode);
        if (result) {
          await SMSHelperRepo.instance.updateSend(id: sendCode, send: true);
        }
        return sendCode.toString();
      }
    }
  }

//static const String setDimmersOnOffPercent = 'C0'; -->excluded
//static const String sendScenario = 'D0';
  //TODO its good but there is multi gsmBoards in system that we must make difference between these... each scenario must separate each device by gsm controller
/*
  Future<bool> sendScenarioByIdByGSM({required int scenarioId}) async {
    List<String> phoneNumber;
    List<BoardsModelEntity> gsmBoards = await SettingHelperRepo.instance
        .getGSMBoards() ?? [];
    for (var gsmBoard in gsmBoards) {
      SmsLoginEntity? smsLoginEntity =
      await SettingHelperRepo.instance.getSMSLogin(gsmBoard.id!);
      if (smsLoginEntity == null) {
        return false;
      } else {
        if (smsLoginEntity.number == null || smsLoginEntity.number == '') {
          showCustomSnackBar('gsm_board_has_not_number'.tr);
          return '';
        }
        phoneNumber = smsLoginEntity.number!;
        String query = 'UPDATE ${AppTableNames.dimmerTbl}'
            ' SET is_on = ${dimmerWithDevice.dimmerEntity.isOn!
            ? 1
            : 0} , value=${dimmerWithDevice.dimmerEntity.value}'
            ' WHERE id=${dimmerWithDevice.dimmerEntity.id};';
        int sendCode = await SMSHelperRepo.instance.insertSmsAndCode(
            phoneNumber: phoneNumber, gsmBoard: gsmBoard, query: [query]);
        bool result = await createAndSendSMSText(
            function: AppSMSCoding.setDimmerOnOffPercent,
            inputs: [
              dimmerWithDevice.dimmerEntity.boardId
                  .toString()
                  .length < 2
                  ? '0' + dimmerWithDevice.dimmerEntity.boardId.toString()
                  : dimmerWithDevice.dimmerEntity.boardId.toString(),
              dimmerWithDevice.dimmerEntity.uniqueId.toString(),
              dimmerWithDevice.dimmerEntity.isOn! ? '1' : '0'
            ],
            pass: smsLoginEntity.password!,
            phoneNumber: phoneNumber,
            sendCode: sendCode);
        if (result) {
          await SMSHelperRepo.instance.updateSend(id: sendCode, send: true);
        }
        return result;
      }
    }
  }
*/

//static const String getScenarioStatus = 'D2';
//static const String onOffScenario = 'D1';
  /*Future<bool> setOnOffScenario({required int ScenarioId}) async {
    String phoneNumber;
    BoardsModelEntity? gsmBoard = await SMSHelperRepo.instance
        .getGSMBoardOfBoard(boardId: dimmerWithDevice.dimmerEntity.boardId!);
    if (gsmBoard == null) {
      return false;
    } else {
      SmsLoginEntity? smsLoginEntity =
      await SettingHelperRepo.instance.getSMSLogin(gsmBoard.id!);
      if (smsLoginEntity == null) {
        return false;
      } else {
        if (smsLoginEntity.number == null || smsLoginEntity.number == '') {
          showCustomSnackBar('gsm_board_has_not_number'.tr);
          return '';
        }
        phoneNumber = smsLoginEntity.number!;
        String query = 'UPDATE ${AppTableNames.dimmerTbl}'
            ' SET is_on = ${dimmerWithDevice.dimmerEntity.isOn!
            ? 1
            : 0} , value=${dimmerWithDevice.dimmerEntity.value}'
            ' WHERE id=${dimmerWithDevice.dimmerEntity.id};';
        int sendCode = await SMSHelperRepo.instance.insertSmsAndCode(
            phoneNumber: phoneNumber, gsmBoard: gsmBoard, query: [query]);
        bool result = await createAndSendSMSText(
            function: AppSMSCoding.setDimmerOnOffPercent,
            inputs: [
              dimmerWithDevice.dimmerEntity.boardId
                  .toString()
                  .length < 2
                  ? '0' + dimmerWithDevice.dimmerEntity.boardId.toString()
                  : dimmerWithDevice.dimmerEntity.boardId.toString(),
              dimmerWithDevice.dimmerEntity.uniqueId.toString(),
              dimmerWithDevice.dimmerEntity.isOn! ? '1' : '0'
            ],
            pass: smsLoginEntity.password!,
            phoneNumber: phoneNumber,
            sendCode: sendCode);
        if (result) {
          await SMSHelperRepo.instance.updateSend(id: sendCode, send: true);
        }
        return result;
      }
    }}*/
//static const String conditionSetter = 'E0';
  Future<String> setConditionSetter(
      {required SensorSetterWithDevices sensorSetterWithDevices}) async {
    String phoneNumber;
    BoardsModelEntity? gsmBoard = await DatabaseHelper.instance
        .getBoardById(sensorSetterWithDevices.sensorSetterEntity.inputBoardId!);
    if (gsmBoard == null || gsmBoard.boardType != 1) {
      return '';
    } else {
      SmsLoginEntity? smsLoginEntity =
          await SettingHelperRepo.instance.getSMSLogin(gsmBoard.id!);
      if (smsLoginEntity == null) {
        return '';
      } else {
        if (!checkNumber(smsLoginEntity.number)) {
          showCustomSnackBar('gsm_board_has_not_number'.tr);
          return '';
        }
        phoneNumber = smsLoginEntity.number!;
        String query = 'UPDATE ${AppTableNames.sensorSetterTbl}'
            ' SET is_on = ${sensorSetterWithDevices.sensorSetterEntity.isOn! ? 1 : 0} ,'
            ' sensor_min=${sensorSetterWithDevices.sensorSetterEntity.sensorMin}'
            ' , sensor_min_siren=${sensorSetterWithDevices.sensorSetterEntity.sensorMinSiren}'
            ' , sensor_max=${sensorSetterWithDevices.sensorSetterEntity.sensorMax}'
            ' , sensor_max_siren=${sensorSetterWithDevices.sensorSetterEntity.sensorMaxSiren}'
            ' , sensor_tolerance= ${sensorSetterWithDevices.sensorSetterEntity.sensorTolerance} '
            ' WHERE id=${sensorSetterWithDevices.sensorSetterEntity.id};';
        int sendCode = await SMSHelperRepo.instance.insertSmsAndCode(
            phoneNumber: phoneNumber, gsmBoard: gsmBoard, query: [query]);
        List<DeviceModelEntity> devicesMin = sensorSetterWithDevices.devicesMin;
        List<String> deviceMinStr = [];
        for (var deviceMin in devicesMin) {
          deviceMinStr
              .add(await SMSHelperRepo.instance.getStringDevice(deviceMin));
        }
        List<DeviceModelEntity> devicesMax = sensorSetterWithDevices.devicesMax;
        List<String> deviceMaxStr = [];
        for (var deviceMax in devicesMax) {
          deviceMaxStr
              .add(await SMSHelperRepo.instance.getStringDevice(deviceMax));
        }
        int aggregateFunc = AppConstants.aggregateFunctions
            .indexOf(sensorSetterWithDevices.sensorSetterEntity.formula!);
        bool result = await createAndSendSMSText(
            function: AppSMSCoding.conditionSetter,
            inputs: [
              sensorSetterWithDevices.sensorTypeModel.id!.addLeadingZeros(2),
              await SMSHelperRepo.instance.getSensorBoardsFromSensorList(
                  sensorSetterWithDevices.sensorSetterEntity.sensorDetectorIds!,
                  sensorSetterWithDevices.sensorTypeModel.sensorTblName!),
              aggregateFunc.addLeadingZeros(2),
              deviceMinStr.isEmpty ? null : 'XX',
              ...deviceMinStr,
              deviceMaxStr.isEmpty ? null : 'ZZ',
              ...deviceMaxStr,
              sensorSetterWithDevices.sensorSetterEntity.sensorMin!
                  .addLeadingZeros(2),
              sensorSetterWithDevices.sensorSetterEntity.sensorMax!
                  .addLeadingZeros(2),
              sensorSetterWithDevices.sensorSetterEntity.sensorTolerance!
                  .addLeadingZeros(2),
              sensorSetterWithDevices.sensorSetterEntity.sensorMinSiren!
                  .addLeadingZeros(2),
              sensorSetterWithDevices.sensorSetterEntity.sensorMaxSiren!
                  .addLeadingZeros(2)
            ],
            pass: smsLoginEntity.password!,
            phoneNumber: phoneNumber,
            sendCode: sendCode);
        if (result) {
          await SMSHelperRepo.instance.updateSend(id: sendCode, send: true);
        }
        return sendCode.toString();
      }
    }
  }

//static const String conditionSetterOnOff = 'E1';-->excluded for setConditionSetter
//static const String sendSMSBoardSetting = 'F1';
  Future<String> setSmsBoardSetting(
      {required List<SettingEntity> settingList}) async {
    String phoneNumber;
    BoardsModelEntity? gsmBoard =
        await DatabaseHelper.instance.getBoardById(settingList.first.boardId!);
    if (gsmBoard == null) {
      return '';
    } else {
      SmsLoginEntity? smsLoginEntity =
          await SettingHelperRepo.instance.getSMSLogin(gsmBoard.id!);
      if (smsLoginEntity != null) {
        if (!checkNumber(smsLoginEntity.number)) {
          showCustomSnackBar('gsm_board_has_not_number'.tr);
          return '';
        }
        phoneNumber = smsLoginEntity.number!;
        List<String> query = [];
        for (var setting in settingList) {
          query.add('UPDATE ${AppTableNames.settingsTbl}'
              ' SET value=${setting.value! ? 1 : 0} '
              ' WHERE id=${setting.id};');
        }
        List<String> settingStr =
            settingList.map((e) => e.value! ? '1' : '0').toList();
        int sendCode = await SMSHelperRepo.instance.insertSmsAndCode(
            phoneNumber: phoneNumber, gsmBoard: gsmBoard, query: query);
        bool result = await createAndSendSMSText(
            function: AppSMSCoding.sendSMSBoardSetting,
            inputs: [
              gsmBoard.uniqueID!.addLeadingZeros(2),
              settingStr.join("")
            ],
            pass: smsLoginEntity.password!,
            phoneNumber: phoneNumber,
            sendCode: sendCode);
        if (result) {
          await SMSHelperRepo.instance.updateSend(id: sendCode, send: true);
        }
        return sendCode.toString();
      } else {
        return '';
      }
    }
  }

//static const String changePassword = 'G1';
  Future<String> setNewPassword(
      {required SmsLoginEntity smsLoginEntity}) async {
    String phoneNumber;
    BoardsModelEntity? gsmBoard =
        await DatabaseHelper.instance.getBoardById(smsLoginEntity.boardId!);
    if (gsmBoard == null) {
      return '';
    } else {
      SmsLoginEntity? oldSmsLoginEntity =
          await SettingHelperRepo.instance.getSMSLogin(gsmBoard.id!);
      if (oldSmsLoginEntity != null) {
        if (!checkNumber(oldSmsLoginEntity.number)) {
          showCustomSnackBar('gsm_board_has_not_number'.tr);
          return '';
        }
        phoneNumber = oldSmsLoginEntity.number!;
        String query = 'UPDATE ${AppTableNames.smsLoginTbl}'
            " SET password='${smsLoginEntity.password}' "
            ' WHERE id=${oldSmsLoginEntity.id};';
        int sendCode = await SMSHelperRepo.instance.insertSmsAndCode(
            phoneNumber: phoneNumber, gsmBoard: gsmBoard, query: [query]);
        bool result = await createAndSendSMSText(
            function: AppSMSCoding.changePassword,
            inputs: [
              gsmBoard.uniqueID!.addLeadingZeros(2),
              smsLoginEntity.password!
            ],
            pass: oldSmsLoginEntity.password!,
            phoneNumber: phoneNumber,
            sendCode: sendCode);
        if (result) {
          await SMSHelperRepo.instance.updateSend(id: sendCode, send: true);
        }
        return sendCode.toString();
      } else {
        return '';
      }
    }
  }

//static const String setContact = 'H1';
  Future<String> set1Contact(
      {required SmsContactEntity smsContactEntity}) async {
    String phoneNumber;
    BoardsModelEntity? gsmBoard =
        await DatabaseHelper.instance.getBoardById(smsContactEntity.boardId!);
    if (gsmBoard == null) {
      return '';
    } else {
      SmsLoginEntity? smsLoginEntity =
          await SettingHelperRepo.instance.getSMSLogin(gsmBoard.id!);
      if (smsLoginEntity == null) {
        return '';
      } else {
        if (!checkNumber(smsLoginEntity.number)) {
          showCustomSnackBar('gsm_board_has_not_number'.tr);
          return '';
        }
        phoneNumber = smsLoginEntity.number!;
        //debugPrint('contact:' + jsonEncode(smsContactEntity.toJson()));
        String query = 'UPDATE ${AppTableNames.smsContactsTbl}'
            " SET phone_number='${smsContactEntity.phoneNumber}' , name='${smsContactEntity.name}'"
            ' WHERE id=${smsContactEntity.id};';
        int sendCode = await SMSHelperRepo.instance.insertSmsAndCode(
            phoneNumber: phoneNumber, gsmBoard: gsmBoard, query: [query]);
        bool result = await createAndSendSMSText(
            function: AppSMSCoding.setContact,
            inputs: [
              gsmBoard.uniqueID!.addLeadingZeros(2),
              smsContactEntity.uniqueId!.addLeadingZeros(2),
              MyPhoneNumber.fromJson(jsonDecode(smsContactEntity.phoneNumber!))
                  .completeNumber
            ],
            pass: smsLoginEntity.password!,
            phoneNumber: phoneNumber,
            sendCode: sendCode);
        if (result) {
          await SMSHelperRepo.instance.updateSend(id: sendCode, send: true);
        }
        return sendCode.toString();
      }
    }
  }

//static const String del1Contact = 'H2';
  Future<String> dell1Contact(
      {required SmsContactEntity smsContactEntity}) async {
    String phoneNumber;
    BoardsModelEntity? gsmBoard =
        await DatabaseHelper.instance.getBoardById(smsContactEntity.boardId!);
    if (gsmBoard == null) {
      return '';
    } else {
      SmsLoginEntity? smsLoginEntity =
          await SettingHelperRepo.instance.getSMSLogin(gsmBoard.id!);
      if (smsLoginEntity == null) {
        return '';
      } else {
        if (!checkNumber(smsLoginEntity.number)) {
          showCustomSnackBar('gsm_board_has_not_number'.tr);
          return '';
        }
        phoneNumber = smsLoginEntity.number!;
        String query = 'UPDATE ${AppTableNames.smsContactsTbl}'
            ' SET active=0 '
            ' WHERE id=${smsContactEntity.id};';
        int sendCode = await SMSHelperRepo.instance.insertSmsAndCode(
            phoneNumber: phoneNumber, gsmBoard: gsmBoard, query: [query]);
        bool result = await createAndSendSMSText(
            function: AppSMSCoding.del1Contact,
            inputs: [
              gsmBoard.uniqueID!.addLeadingZeros(2),
              smsContactEntity.id!.addLeadingZeros(2)
            ],
            pass: smsLoginEntity.password!,
            phoneNumber: phoneNumber,
            sendCode: sendCode);
        if (result) {
          await SMSHelperRepo.instance.updateSend(id: sendCode, send: true);
        }
        return sendCode.toString();
      }
    }
  }

//static const String delAllContacts = 'H0';
  Future<String> dellAllContact({required int boardId}) async {
    String phoneNumber;
    BoardsModelEntity? gsmBoard =
        await DatabaseHelper.instance.getBoardById(boardId);
    if (gsmBoard == null) {
      return '';
    } else {
      SmsLoginEntity? smsLoginEntity =
          await SettingHelperRepo.instance.getSMSLogin(gsmBoard.id!);
      if (smsLoginEntity == null) {
        return '';
      } else {
        if (!checkNumber(smsLoginEntity.number)) {
          showCustomSnackBar('gsm_board_has_not_number'.tr);
          return '';
        }
        phoneNumber = smsLoginEntity.number!;
        String query = 'UPDATE ${AppTableNames.smsContactsTbl}'
            ' SET phone_number=${null}, name=${null} '
            ' WHERE unique_id<>1 and board_id=${gsmBoard.id};';
        int sendCode = await SMSHelperRepo.instance.insertSmsAndCode(
            phoneNumber: phoneNumber, gsmBoard: gsmBoard, query: [query]);
        bool result = await createAndSendSMSText(
            function: AppSMSCoding.delAllContacts,
            inputs: [
              gsmBoard.uniqueID!.addLeadingZeros(2),
            ],
            pass: smsLoginEntity.password!,
            phoneNumber: phoneNumber,
            sendCode: sendCode);
        if (result) {
          await SMSHelperRepo.instance.updateSend(id: sendCode, send: true);
        }
        return sendCode.toString();
      }
    }
  }

//static const String readAllSensorsOfBoard = 'I1';
  Future<String> readAllSensorsOfSensorBoard(
      {required BoardsModelEntity boardsModelEntity}) async {
    String phoneNumber;
    BoardsModelEntity? gsmBoard = await SMSHelperRepo.instance
        .getGSMBoardOfBoard(boardId: boardsModelEntity.id!);
    if (gsmBoard == null) {
      return '';
    } else {
      SmsLoginEntity? smsLoginEntity =
          await SettingHelperRepo.instance.getSMSLogin(gsmBoard.id!);
      if (smsLoginEntity == null) {
        return '';
      } else {
        if (!checkNumber(smsLoginEntity.number)) {
          showCustomSnackBar('gsm_board_has_not_number'.tr);
          return '';
        }
        phoneNumber = smsLoginEntity.number!;
        int sendCode = await SMSHelperRepo.instance.insertSmsAndCode(
            phoneNumber: phoneNumber, gsmBoard: gsmBoard, query: []);
        bool result = await createAndSendSMSText(
            sendCode: sendCode,
            function: AppSMSCoding.readAllSensorsOf1SensorBoard,
            inputs: [
              boardsModelEntity.uniqueID!.addLeadingZeros(2),
            ],
            pass: smsLoginEntity.password!,
            phoneNumber: phoneNumber);
        if (result) {
          await SMSHelperRepo.instance.updateSend(id: sendCode, send: true);
        }
        return sendCode.toString();
      }
    }
  }

//static const String readAllConfigurationOfGsmBoard='I2';
  Future<String> readAllConfigurationOfGsmBoard(
      {required BoardsModelEntity boardsModelEntity}) async {
    String phoneNumber;
    BoardsModelEntity? gsmBoard = await SMSHelperRepo.instance
        .getGSMBoardOfBoard(boardId: boardsModelEntity.id!);
    if (gsmBoard == null) {
      return '';
    } else {
      SmsLoginEntity? smsLoginEntity =
          await SettingHelperRepo.instance.getSMSLogin(gsmBoard.id!);
      if (smsLoginEntity == null) {
        return '';
      } else {
        if (!checkNumber(smsLoginEntity.number)) {
          showCustomSnackBar('gsm_board_has_not_number'.tr);
          return '';
        }
        phoneNumber = smsLoginEntity.number!;
        int sendCode = await SMSHelperRepo.instance.insertSmsAndCode(
            phoneNumber: phoneNumber, gsmBoard: gsmBoard, query: []);
        bool result = await createAndSendSMSText(
            sendCode: sendCode,
            function: AppSMSCoding.readAllConfigurationOfGsmBoard,
            inputs: [
              boardsModelEntity.uniqueID!.addLeadingZeros(2),
            ],
            pass: smsLoginEntity.password!,
            phoneNumber: phoneNumber);
        if (result) {
          await SMSHelperRepo.instance.updateSend(id: sendCode, send: true);
        }
        return sendCode.toString();
      }
    }
  }

//static const String readAllContactsOfGsmBoard='I3';
  Future<String> readAllContactsOfGsmBoard({required int boardId}) async {
    String phoneNumber;
    BoardsModelEntity? gsmBoard =
        await SMSHelperRepo.instance.getGSMBoardOfBoard(boardId: boardId);
    if (gsmBoard == null) {
      return '';
    } else {
      SmsLoginEntity? smsLoginEntity =
          await SettingHelperRepo.instance.getSMSLogin(gsmBoard.id!);
      if (smsLoginEntity == null) {
        return '';
      } else {
        if (!checkNumber(smsLoginEntity.number)) {
          showCustomSnackBar('gsm_board_has_not_number'.tr);
          return '';
        }
        phoneNumber = smsLoginEntity.number!;
        int sendCode = await SMSHelperRepo.instance.insertSmsAndCode(
            phoneNumber: phoneNumber, gsmBoard: gsmBoard, query: []);
        bool result = await createAndSendSMSText(
            sendCode: sendCode,
            function: AppSMSCoding.readAllContactsOfGsmBoard,
            inputs: [
              gsmBoard.uniqueID!.addLeadingZeros(2),
            ],
            pass: smsLoginEntity.password!,
            phoneNumber: phoneNumber);
        if (result) {
          await SMSHelperRepo.instance.updateSend(id: sendCode, send: true);
        }
        return sendCode.toString();
      }
    }
  }

//static const String readDimmerBoard = 'I4';
  Future<String> readDimmerBoard(
      {required BoardsModelEntity boardsModelEntity}) async {
    String phoneNumber;
    BoardsModelEntity? gsmBoard = await SMSHelperRepo.instance
        .getGSMBoardOfBoard(boardId: boardsModelEntity.id!);
    if (gsmBoard == null) {
      return '';
    } else {
      SmsLoginEntity? smsLoginEntity =
          await SettingHelperRepo.instance.getSMSLogin(gsmBoard.id!);
      if (smsLoginEntity == null) {
        return '';
      } else {
        if (!checkNumber(smsLoginEntity.number)) {
          showCustomSnackBar('gsm_board_has_not_number'.tr);
          return '';
        }
        phoneNumber = smsLoginEntity.number!;
        int sendCode = await SMSHelperRepo.instance.insertSmsAndCode(
            phoneNumber: phoneNumber, gsmBoard: gsmBoard, query: []);
        bool result = await createAndSendSMSText(
            sendCode: sendCode,
            function: AppSMSCoding.readDimmerBoard,
            inputs: [
              boardsModelEntity.uniqueID!.addLeadingZeros(2),
            ],
            pass: smsLoginEntity.password!,
            phoneNumber: phoneNumber);
        if (result) {
          await SMSHelperRepo.instance.updateSend(id: sendCode, send: true);
        }
        return sendCode.toString();
      }
    }
  }

//static const String readRelay1TimeBoard = 'I5';
  Future<String> readRelay1TimeBoard(
      {required BoardsModelEntity boardsModelEntity}) async {
    String phoneNumber;
    BoardsModelEntity? gsmBoard = await SMSHelperRepo.instance
        .getGSMBoardOfBoard(boardId: boardsModelEntity.id!);
    if (gsmBoard == null) {
      return '';
    } else {
      SmsLoginEntity? smsLoginEntity =
          await SettingHelperRepo.instance.getSMSLogin(gsmBoard.id!);
      if (smsLoginEntity == null) {
        return '';
      } else {
        if (!checkNumber(smsLoginEntity.number)) {
          showCustomSnackBar('gsm_board_has_not_number'.tr);
          return '';
        }
        phoneNumber = smsLoginEntity.number!;
        int sendCode = await SMSHelperRepo.instance.insertSmsAndCode(
            phoneNumber: phoneNumber, gsmBoard: gsmBoard, query: []);
        bool result = await createAndSendSMSText(
            sendCode: sendCode,
            function: AppSMSCoding.readRelay1TimeBoard,
            inputs: [
              boardsModelEntity.uniqueID!.addLeadingZeros(2),
            ],
            pass: smsLoginEntity.password!,
            phoneNumber: phoneNumber);
        if (result) {
          await SMSHelperRepo.instance.updateSend(id: sendCode, send: true);
        }
        return sendCode.toString();
      }
    }
  }

//static const String setBoardTime = 'T1';
  Future<String> setGSMBoardTime(
      {required String boardTime,
      required int boardDay,
      required int boardId}) async {
    String phoneNumber;
    BoardsModelEntity? gsmBoard =
        await DatabaseHelper.instance.getBoardById(boardId);
    if (gsmBoard == null) {
      return '';
    } else {
      SmsLoginEntity? smsLoginEntity =
          await SettingHelperRepo.instance.getSMSLogin(gsmBoard.id!);
      if (smsLoginEntity == null) {
        return '';
      } else {
        if (!checkNumber(smsLoginEntity.number)) {
          showCustomSnackBar('gsm_board_has_not_number'.tr);
          return '';
        }
        phoneNumber = smsLoginEntity.number!;
        int sendCode = await SMSHelperRepo.instance.insertSmsAndCode(
            phoneNumber: phoneNumber, gsmBoard: gsmBoard, query: []);
        bool result = await createAndSendSMSText(
            function: AppSMSCoding.setBoardTime,
            inputs: [
              gsmBoard.uniqueID!.addLeadingZeros(2),
              boardDay.addLeadingZeros(2),
              boardTime,
            ],
            pass: smsLoginEntity.password!,
            phoneNumber: phoneNumber,
            sendCode: sendCode);
        if (result) {
          await SMSHelperRepo.instance.updateSend(id: sendCode, send: true);
        }
        return sendCode.toString();
      }
    }
  }

//static const String totalSystemStatus = 'Z0';
  Future<bool> runQuery(String sendCode) async {
    return await SMSHelperRepo.instance.runQuery(sendCode: int.parse(sendCode));
  }

  bool checkNumber(String? number) {
    //debugPrint('number input:' + number.toString());
    if (number == null || number == '') {
      return false;
    } else {
      if (MyPhoneNumber.fromJson(jsonDecode(number)).number == '') {
        return false;
      }
      return true;
    }
  }
}
