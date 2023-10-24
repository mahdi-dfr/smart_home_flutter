import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:turkeysh_smart_home/Helpers/database_helper.dart';
import 'package:turkeysh_smart_home/Utils/app_constants.dart';
import 'package:turkeysh_smart_home/Utils/app_tables_names.dart';
import 'package:turkeysh_smart_home/data/model/body/phone_number.dart';
import 'package:turkeysh_smart_home/data/model/db_models/boards_model_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/sensor_type_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/setting_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/sms_contact_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/sms_login_entity.dart';

class SettingHelperRepo {
  SettingHelperRepo._privateConstructor();

  static final SettingHelperRepo instance =
      SettingHelperRepo._privateConstructor();

  Future<bool> hasGSMBoard() async {
    return (await getGSMBoards()) != null && (await getGSMBoards())!.isNotEmpty;
  }

  Future<bool> hasWifiBoard() async {
    return (await getWifiBoards()) != null &&
        (await getWifiBoards())!.isNotEmpty;
  }

  Future<List<BoardsModelEntity>?> getGSMBoards() async {
    List<BoardsModelEntity> gsmBoards = [];
    List<int>? ids = await getGSMBoardTypeId(AppConstants.gsmBoardsName);
    Database db = await DatabaseHelper.instance.database;
    if (ids != null) {
      List ids1 = [...ids, 1];
      var boards = await db.query(AppTableNames.boardsTbl,
          whereArgs: ids1,
          where:
              'board_type IN (${ids.map((_) => '?').join(', ')}) and active=?');
      gsmBoards = boards.isNotEmpty
          ? boards.map((e) => BoardsModelEntity.fromJson(e)).toList()
          : [];
    }
    return gsmBoards == [] ? null : gsmBoards;
  }

  Future<List<int>?> getGSMBoardTypeId(List<String> gsmBoardTypes) async {
    List<int> ids = [];
    Database db = await DatabaseHelper.instance.database;
    List types = [...gsmBoardTypes, 1];
    var boardTypes = await db.query(AppTableNames.boardTypeTbl,
        whereArgs: types,
        where:
            'board_type_name IN (${gsmBoardTypes.map((_) => '?').join(', ')}) and active=?');
    ids = boardTypes.isNotEmpty
        ? boardTypes.map((e) => int.parse(e['id'].toString())).toList()
        : [];
    ////debugPrint('idsSMS:' + ids.toString());
    return ids == [] ? null : ids;
  }

  Future<List<BoardsModelEntity>?> getWifiBoards() async {
    List<BoardsModelEntity> wifiBoards = [];
    List<int>? ids = await getWifiBoardTypeId(AppConstants.wifiBoardsName);
    Database db = await DatabaseHelper.instance.database;
    if (ids != null) {
      List ids1 = [...ids, 1];
      var boards = await db.query(AppTableNames.boardsTbl,
          whereArgs: ids1,
          where:
              'board_type IN (${ids.map((_) => '?').join(', ')}) and active=?');
      wifiBoards = boards.isNotEmpty
          ? boards.map((e) => BoardsModelEntity.fromJson(e)).toList()
          : [];
    }
    return wifiBoards == [] ? null : wifiBoards;
  }

  Future<List<int>?> getWifiBoardTypeId(List<String> wifiBoardTypes) async {
    List<int> ids = [];
    Database db = await DatabaseHelper.instance.database;
    List types = [...wifiBoardTypes, 1];
    var boardTypes = await db.query(AppTableNames.boardTypeTbl,
        whereArgs: types,
        where:
            'board_type_name IN (${wifiBoardTypes.map((_) => '?').join(', ')}) and active=?');
    ids = boardTypes.isNotEmpty
        ? boardTypes.map((e) => int.parse(e['id'].toString())).toList()
        : [];
    //debugPrint('idsWifi:' + ids.toString());
    return ids == [] ? null : ids;
  }

  Future<bool> writeSettingsOfGSMBoardIfIs(int boardId) async {
    Database db = await DatabaseHelper.instance.database;
    List<int> gsmBoardIds =
        (await getGSMBoardTypeId(AppConstants.gsmBoardsName)) ?? [];
    if (gsmBoardIds.contains(await getBoardTypeId(boardId))) {
      List<Map<String, dynamic>> values = [];
      values.add(SettingEntity(
              settingName: 'sms',
              active: true,
              boardId: boardId,
              value: true,
              createdAt: DateTime.now().millisecondsSinceEpoch,
              updatedAt: DateTime.now().millisecondsSinceEpoch,
              uniqueId: 1)
          .toJson());
      values.add(SettingEntity(
              settingName: 'voice_call',
              boardId: boardId,
              active: true,
              value: true,
              createdAt: DateTime.now().millisecondsSinceEpoch,
              updatedAt: DateTime.now().millisecondsSinceEpoch,
              uniqueId: 2)
          .toJson());
      values.add(SettingEntity(
              settingName: 'electricity_sms',
              boardId: boardId,
              active: true,
              value: true,
              createdAt: DateTime.now().millisecondsSinceEpoch,
              updatedAt: DateTime.now().millisecondsSinceEpoch,
              uniqueId: 3)
          .toJson());
      values.add(SettingEntity(
              settingName: 'remote_sms',
              boardId: boardId,
              active: true,
              value: true,
              createdAt: DateTime.now().millisecondsSinceEpoch,
              updatedAt: DateTime.now().millisecondsSinceEpoch,
              uniqueId: 4)
          .toJson());
      values.add(SettingEntity(
              settingName: 'device_language',
              active: true,
              boardId: boardId,
              value: true,
              createdAt: DateTime.now().millisecondsSinceEpoch,
              updatedAt: DateTime.now().millisecondsSinceEpoch,
              uniqueId: 5)
          .toJson());
      values.add(SettingEntity(
              settingName: 'remote_active',
              active: true,
              value: true,
              boardId: boardId,
              createdAt: DateTime.now().millisecondsSinceEpoch,
              updatedAt: DateTime.now().millisecondsSinceEpoch,
              uniqueId: 6)
          .toJson());
      values.add(SettingEntity(
              settingName: 'board_mode_normal',
              active: true,
              value: true,
              boardId: boardId,
              createdAt: DateTime.now().millisecondsSinceEpoch,
              updatedAt: DateTime.now().millisecondsSinceEpoch,
              uniqueId: 7)
          .toJson());
      bool result = true;
      for (var value in values) {
        // //debugPrint(value.toString());
        result =
            result && await db.insert(AppTableNames.settingsTbl, value) > 0;
      }
      return result;
    } else {
      return true;
    }
  }

  Future<bool> insertGsmLoginIfIs(int boardId) async {
    //debugPrint('board_id:' + boardId.toString());
    Database db = await DatabaseHelper.instance.database;
    List<int> gsmBoardIds =
        (await getGSMBoardTypeId(AppConstants.gsmBoardsName)) ?? [];
    //debugPrint('gsmBoardIds:' + gsmBoardIds.toString());
    SmsLoginEntity? smsLoginEntity = await getSMSLogin(boardId);
    int smsLoginId;
    if (gsmBoardIds.contains(await getBoardTypeId(boardId))) {
      if (smsLoginEntity == null) {
        smsLoginId = await db.insert(
            AppTableNames.smsLoginTbl,
            SmsLoginEntity(
              createdAt: DateTime.now().millisecondsSinceEpoch,
              updatedAt: DateTime.now().millisecondsSinceEpoch,
              password: '*1234*',
              number: jsonEncode(MyPhoneNumber(
                number: '',
                countryCode: '98',
                countryISOCode: 'IR',
              ).toJson()),
              active: true,
              boardId: boardId,
            ).toJson());
        //debugPrint('sms_login_id:' + smsLoginId.toString());
      } else {
        if (!smsLoginEntity.active!) {
          smsLoginEntity.active = true;
          smsLoginEntity.updatedAt = DateTime.now().millisecondsSinceEpoch;
          smsLoginEntity.password = AppConstants.defaultGSMPassword;
          smsLoginId = await db.update(
              AppTableNames.smsLoginTbl, smsLoginEntity.toJson(),
              where: 'id=?', whereArgs: [smsLoginEntity.id]);
        } else {
          smsLoginId = smsLoginEntity.id!;
        }
        //debugPrint('updated_login_id:' + smsLoginId.toString());
      }
    } else {
      if (smsLoginEntity != null &&
          smsLoginEntity.active != null &&
          smsLoginEntity.active!) {
        smsLoginEntity.active = false;
        smsLoginId = (await db.update(
            AppTableNames.smsLoginTbl, smsLoginEntity.toJson(),
            whereArgs: [smsLoginEntity.id], where: 'id=?'));
      } else {
        smsLoginId = 1;
      }
    }
    return smsLoginId > 0;
  }

  Future<bool> insertGsmContactIfIs(int boardId) async {
    //debugPrint('board_id:' + boardId.toString());
    Database db = await DatabaseHelper.instance.database;
    List<int> gsmBoardIds =
        (await getGSMBoardTypeId(AppConstants.gsmBoardsName)) ?? [];
    //debugPrint('gsmBoardIds:' + gsmBoardIds.toString());
    List<SmsContactEntity>? smsContactsEntity = await getSMSContacts(boardId);
    List<int> smsContactsId = [];
    if (gsmBoardIds.contains(await getBoardTypeId(boardId))) {
      if (smsContactsEntity == null) {
        for (int i = 0; i < 3; i++) {
          smsContactsId.add(await db.insert(
              AppTableNames.smsContactsTbl,
              SmsContactEntity(
                createdAt: DateTime.now().millisecondsSinceEpoch,
                updatedAt: DateTime.now().millisecondsSinceEpoch,
                call: true,
                sms: true,
                phoneNumber: jsonEncode(MyPhoneNumber(
                  number: '',
                  countryCode: '98',
                  countryISOCode: 'IR',
                ).toJson()),
                uniqueId: await DatabaseHelper.instance.getUniqueId(
                    AppTableNames.smsContactsTbl,
                    categoryName: 'board_id',
                    categoryValue: boardId),
                active: true,
                boardId: boardId,
              ).toJson()));
        }
        for (int i = 0; i < 6; i++) {
          smsContactsId.add(await db.insert(
              AppTableNames.smsContactsTbl,
              SmsContactEntity(
                createdAt: DateTime.now().millisecondsSinceEpoch,
                updatedAt: DateTime.now().millisecondsSinceEpoch,
                call: false,
                sms: true,
                phoneNumber: jsonEncode(MyPhoneNumber(
                  number: '',
                  countryCode: '98',
                  countryISOCode: 'IR',
                ).toJson()),
                uniqueId: await DatabaseHelper.instance
                    .getUniqueId(AppTableNames.smsContactsTbl),
                active: true,
                boardId: boardId,
              ).toJson()));
        }
        //debugPrint('sms_login_id:' + smsContactsId.toString());
      } else {
        for (var smsContact in smsContactsEntity) {
          if (!smsContact.active!) {
            smsContact.active = true;
            smsContact.updatedAt = DateTime.now().millisecondsSinceEpoch;
            smsContact.phoneNumber = null;
            smsContact.name = null;
            smsContact.boardId = boardId;
            smsContactsId.add(await db.update(
                AppTableNames.smsContactsTbl, smsContact.toJson(),
                where: 'id=?', whereArgs: [smsContact.id]));
            //debugPrint('updated_login_id:' + smsContact.toString());
          } else {
            smsContact.updatedAt = DateTime.now().millisecondsSinceEpoch;
            smsContact.boardId = boardId;
            smsContactsId.add(await db.update(
                AppTableNames.smsContactsTbl, smsContact.toJson(),
                where: 'id=?', whereArgs: [smsContact.id]));
            //debugPrint('updated_login_id:' + smsContact.toString());
          }
        }
      }
    } else {
      if (smsContactsEntity != null) {
        smsContactsEntity =
            smsContactsEntity.where((element) => element.active!).toList();
        for (var smsContact in smsContactsEntity) {
          smsContact.active = false;
          smsContact.updatedAt = DateTime.now().millisecondsSinceEpoch;
          smsContact.boardId = boardId;
          smsContactsId.add((await db.update(
              AppTableNames.smsLoginTbl, smsContact.toJson(),
              whereArgs: [smsContact.id], where: 'id=?')));
        }
      } else {
        smsContactsId = [1];
      }
    }
    return smsContactsId.isNotEmpty;
  }

  Future<SmsLoginEntity?> getSMSLogin(int boardId) async {
    Database db = await DatabaseHelper.instance.database;
    var smsLogins = await db.query(AppTableNames.smsLoginTbl,
        whereArgs: [boardId], where: 'board_id=?');
    //debugPrint('getSmsLogin:' + _smsLogins.toString());
    return smsLogins.isNotEmpty
        ? smsLogins.map((e) => SmsLoginEntity.fromJson(e)).toList().first
        : null;
  }

  Future<SmsLoginEntity?> getActiveSMSLogin(int boardId) async {
    Database db = await DatabaseHelper.instance.database;
    var smsLogins = await db.query(AppTableNames.smsLoginTbl,
        whereArgs: [boardId, 1], where: 'board_id=? and active=?');
    //debugPrint('getSmsLogin:' + _smsLogins.toString());
    return smsLogins.isNotEmpty
        ? smsLogins.map((e) => SmsLoginEntity.fromJson(e)).toList().first
        : null;
  }

  Future<List<SmsContactEntity>?> getSMSContacts(int boardId) async {
    Database db = await DatabaseHelper.instance.database;
    var smsContacts = await db.query(AppTableNames.smsContactsTbl,
        whereArgs: [boardId], where: 'board_id=?');
    //debugPrint('getSmsLogin:' + _smsContacts.toString());
    return smsContacts.isNotEmpty
        ? smsContacts.map((e) => SmsContactEntity.fromJson(e)).toList()
        : null;
  }

  Future<SmsContactEntity?> getSMSContactById(int contactId) async {
    Database db = await DatabaseHelper.instance.database;
    var smsContact = await db.query(AppTableNames.smsContactsTbl,
        whereArgs: [contactId], where: 'id=?');
    //debugPrint('getSmsContact:' + _smsContact.toString());
    return smsContact.isNotEmpty
        ? smsContact.map((e) => SmsContactEntity.fromJson(e)).toList().first
        : null;
  }

  Future<List<SmsContactEntity>?> getActiveSMSContacts(int boardId) async {
    Database db = await DatabaseHelper.instance.database;
    var smsContacts = await db.query(AppTableNames.smsContactsTbl,
        whereArgs: [boardId, 1], where: 'board_id=? and active=?');
    //debugPrint('getSmsLogin:' + _smsContacts.toString());
    return smsContacts.isNotEmpty
        ? smsContacts.map((e) => SmsContactEntity.fromJson(e)).toList()
        : null;
  }

  Future<int> getBoardTypeId(int boardId) async {
    return (await DatabaseHelper.instance.getBoardById(boardId))!.boardType!;
  }

  Future<bool> putPhoneNumber(
      {required SmsLoginEntity loginEntity,
      required String phoneNumber}) async {
    Database db = await DatabaseHelper.instance.database;
    loginEntity.number = phoneNumber;
    loginEntity.updatedAt = DateTime.now().millisecondsSinceEpoch;
    loginEntity.active = true;
    return await db.update(AppTableNames.smsLoginTbl, loginEntity.toJson(),
            where: 'id=?', whereArgs: [loginEntity.id]) >
        0;
  }

  Future<bool> changePassword(
      {required SmsLoginEntity loginEntity, required String newPass}) async {
    Database db = await DatabaseHelper.instance.database;
    loginEntity.password = newPass;
    return await db.update(AppTableNames.smsLoginTbl, loginEntity.toJson(),
            where: 'id=?', whereArgs: [loginEntity.id]) >
        0;
  }

  Future<bool> updateContact(
      int contactId, String? name, String? phNumber) async {
    Database db = await DatabaseHelper.instance.database;
    SmsContactEntity? contact = await getSMSContactById(contactId);
    if (contact != null) {
      contact.name = name;
      contact.phoneNumber = phNumber;
      return (await db.update(AppTableNames.smsContactsTbl, contact.toJson(),
              whereArgs: [contactId], where: 'id=?')) >
          0;
    }
    return false;
  }

  Future<List<SensorTypeModel>> getActiveSensorTypes() async {
    Database db = await DatabaseHelper.instance.database;
    var tmpList = await db.query(AppTableNames.sensorTypeTbl,
        whereArgs: [1], where: 'active=?');
    return tmpList.isEmpty
        ? []
        : tmpList.map((e) => SensorTypeModel.fromJson(e)).toList();
  }

  Future<bool> deleteGsmContactsOfBoard({required int boardId}) async {
    List<SmsContactEntity>? smsContacts = await getSMSContacts(boardId);
    if (smsContacts == null) {
      return true;
    } else {
      for (var smsContact in smsContacts) {
        smsContact.active = false;
        smsContact.updatedAt = DateTime.now().millisecondsSinceEpoch;
        await updateGSMContact(smsContact);
      }
      return true;
    }
  }

  Future<bool> deleteGsmLoginOfBoard({required int boardId}) async {
    SmsLoginEntity? smsLogin = await getSMSLogin(boardId);
    if (smsLogin == null) {
      return true;
    } else {
      await updateGSMLogin(smsLogin);
      return true;
    }
  }

  Future<bool> updateGSMContact(SmsContactEntity smsContactEntity) async {
    Database db = await DatabaseHelper.instance.database;
    return await db.update(
            AppTableNames.smsContactsTbl, smsContactEntity.toJson(),
            where: 'id=?', whereArgs: [smsContactEntity.id]) >
        0;
  }

  Future<bool> updateGSMLogin(SmsLoginEntity smsLoginEntity) async {
    Database db = await DatabaseHelper.instance.database;
    return await db.update(AppTableNames.smsLoginTbl, smsLoginEntity.toJson(),
            where: 'id=?', whereArgs: [smsLoginEntity.id]) >
        0;
  }
}
