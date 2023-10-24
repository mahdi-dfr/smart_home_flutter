import 'package:sqflite/sqflite.dart';
import 'package:turkeysh_smart_home/Helpers/database_helper.dart';
import 'package:turkeysh_smart_home/Utils/app_constants.dart';
import 'package:turkeysh_smart_home/Utils/app_tables_names.dart';
import 'package:turkeysh_smart_home/data/model/db_models/board_with_board_type.dart';
import 'package:turkeysh_smart_home/data/model/db_models/boards_model_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/device_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/device_kind_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/sensor_detection_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/sensor_setter_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/sensor_type_entity.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/device_with_full_data.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/sensor_detection_with_device.dart';

class SensorSetterHelperRepo {
  SensorSetterHelperRepo._privateConstructor();

  static final SensorSetterHelperRepo instance =
      SensorSetterHelperRepo._privateConstructor();

  Future<List<SensorSetterEntity>> getActiveSensorSetters() async {
    Database db = await DatabaseHelper.instance.database;
    var setters = await db.query(AppTableNames.sensorSetterTbl,
        where: 'active=?', whereArgs: [1]);
    //debugPrint('setters:' + jsonEncode(setters));
    return setters.isNotEmpty
        ? setters.map((e) => SensorSetterEntity.fromJson(e)).toList()
        : [];
  }

  Future<bool> insertSensorSetter(SensorSetterEntity setterEntity) async {
    Database db = await DatabaseHelper.instance.database;
    setterEntity.createdAt ??= DateTime.now().millisecondsSinceEpoch;
    setterEntity.updatedAt ??= DateTime.now().millisecondsSinceEpoch;
    setterEntity.sensorMaxDevices ??= [];
    setterEntity.sensorMinDevices ??= [];
    setterEntity.active ??= true;
    setterEntity.isOn ??= false;
    setterEntity.sensorDetectorIds ??= [];
    setterEntity.uniqueId ??= await DatabaseHelper.instance
        .getUniqueId(AppTableNames.sensorSetterTbl);
    setterEntity.formula ??= setterEntity.sensorDetectorIds!.length > 1
        ? AppConstants.aggregateFunctions[0]
        : null;
    //debugPrint('sensorsSelected:' + setterEntity.toJson().toString());
    int result =
        await db.insert(AppTableNames.sensorSetterTbl, setterEntity.toJson());
    return result > 0;
  }

  Future<List<SensorDetectionWithDevice>?> getActiveSensorsOfInputBoard(
      int inputBoardId, int sensorTypeId) async {
    Database db = await DatabaseHelper.instance.database;
    var sensor = await db.query(AppTableNames.sensorTypeTbl,
        where: 'id=?', whereArgs: [sensorTypeId]);
    SensorTypeModel sensorEntity =
        sensor.map((e) => SensorTypeModel.fromJson(e)).toList().first;
    String tblName = sensorEntity.sensorTblName!;
    var gasSensors = await db.rawQuery(
        'select  $tblName.* from $tblName inner join ${AppTableNames.boardsTbl} '
        ' on $tblName.board_id=${AppTableNames.boardsTbl}.id where (${AppTableNames.boardsTbl}.sms_controller_board_id=? '
        ' or ${AppTableNames.boardsTbl}.wifi_controller_board_id=? ) and '
        ' ${AppTableNames.boardsTbl}.active=? and $tblName.active=? ;',
        [inputBoardId, inputBoardId, 1, 1]);
    //debugPrint('god is all:' + gasSensors.toString());
    List<SensorDetectionWithDevice> temp = [];
    for (var gasSensor in gasSensors) {
      SensorDetectionEntity gas = SensorDetectionEntity.fromJson(gasSensor);
      if (gas.deviceId != 0) {
        temp.add(SensorDetectionWithDevice(
            sensorDetectionEntity: gas,
            deviceModelEntity:
                await DatabaseHelper.instance.getDeviceById(gas.deviceId!)));
      }
    }
    return temp.isEmpty ? null : temp;
  }

  Future<List<BoardsModelEntity>> getAllBoardsWithInput(
      int inputBoardId) async {
    Database db = await DatabaseHelper.instance.database;
    var boards = await db.query(AppTableNames.boardsTbl,
        whereArgs: [inputBoardId, inputBoardId, 1],
        where: '(sms_controller_board_id=? '
            ' or wifi_controller_board_id=? ) and active=?');
    return boards.isNotEmpty
        ? boards.map((e) => BoardsModelEntity.fromJson(e)).toList()
        : [];
  }

  Future<List<DeviceWithFullData>> getOutputDevices(int inputBoardId) async {
    List<DeviceWithFullData> temp = [];
    List<BoardsModelEntity> _boardsTotal =
        await getAllBoardsWithInput(inputBoardId);
    List<DeviceModelEntity> devices = [];
    for (var board in _boardsTotal) {
      devices.addAll(
          await DatabaseHelper.instance.getActiveDevicesOfBoard(board.id!));
    }
    devices.addAll(
        await DatabaseHelper.instance.getActiveDevicesOfBoard(inputBoardId));
    for (var device in devices) {
      temp.add(DeviceWithFullData(
          deviceModelEntity: device,
          deviceKindEntity:
              await getActiveDeviceKindById(device.deviceKindId)));
    }
    temp = temp.where((element) {
      return element.deviceKindEntity!.output!;
    }).toList();
    return temp;
  }

  Future<List<BoardsModelEntity>?> getInputBoards() async {
    List<BoardsModelEntity> temp = [];
    List<BoardWithBoardType> boards =
        await DatabaseHelper.instance.getActiveBoardsWithBoardType();
    boards = boards.where((element) {
      return element.boardTypeEntity!.boardTypeInput == 1;
    }).toList();
    for (var board in boards) {
      temp.add(board.boardsModelEntity);
    }
    return temp == [] ? null : temp;
  }

  Future<DeviceKindEntity?> getActiveDeviceKindById(int deviceKindId) async {
    Database db = await DatabaseHelper.instance.database;
    var kinds = await db.query(AppTableNames.deviceKindsTbl,
        where: 'id=? and active=?', whereArgs: [deviceKindId, 1]);
    return kinds.isEmpty
        ? null
        : kinds.map((e) => DeviceKindEntity.fromJson(e)).toList().first;
  }

  Future<List<SensorDetectionWithDevice>> getSensorsFromSensorTypeModelTbl(
      List<int> ids, String sensorTblName) async {
    //debugPrint('god im believe you:' + ids.toString());
    //debugPrint('god i miss you:' + sensorTblName.toString());
    Database db = await DatabaseHelper.instance.database;
    List<int> ids1 = [...ids, 1];
    var sensors = await db.query(sensorTblName,
        whereArgs: ids1,
        where: 'id IN (${ids.map((_) => '?').join(', ')}) and active=?');
    List<SensorDetectionEntity> sensorList = sensors.isNotEmpty
        ? sensors.map((e) => SensorDetectionEntity.fromJson(e)).toList()
        : [];
    //debugPrint('sensors:' + sensorList.toString());
    List<SensorDetectionWithDevice> temp = [];
    for (var sensor in sensorList) {
      if (sensor.deviceId != 0) {
        temp.add(SensorDetectionWithDevice(
            sensorDetectionEntity: sensor,
            deviceModelEntity:
                await DatabaseHelper.instance.getDeviceById(sensor.deviceId!)));
      }
    }
    return temp.isEmpty ? [] : temp;
  }

  Future<List<SensorTypeModel>> getActiveSensorTypeModels() async {
    Database db = await DatabaseHelper.instance.database;
    var sensorTypes = await db
        .query(AppTableNames.sensorTypeTbl, where: 'active=?', whereArgs: [1]);
    return sensorTypes.isNotEmpty
        ? sensorTypes.map((e) => SensorTypeModel.fromJson(e)).toList()
        : [];
  }

  Future<bool> deleteSensorSetter(int id) async {
    Database db = await DatabaseHelper.instance.database;
    SensorSetterEntity? setterEntity = await getActiveSensorSetterById(id);
    if (setterEntity != null) {
      setterEntity.active = false;
      return (await db.update(
              AppTableNames.sensorSetterTbl, setterEntity.toJson(),
              where: 'id=?', whereArgs: [setterEntity.id])) >
          0;
    }
    return true;
  }

  Future<SensorSetterEntity?> getActiveSensorSetterById(int id) async {
    Database db = await DatabaseHelper.instance.database;
    var setter = await db.query(AppTableNames.sensorSetterTbl,
        whereArgs: [id, 1], where: 'id=? and active=?');
    return setter.isNotEmpty
        ? setter.map((e) => SensorSetterEntity.fromJson(e)).toList().first
        : null;
  }

  Future<void> deleteAllSensorSetter() async {
    Database db = await DatabaseHelper.instance.database;
    db.delete(AppTableNames.sensorSetterTbl);
  }
}
