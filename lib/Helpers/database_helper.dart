import 'dart:io';
import 'dart:math' as math;
import 'package:get/get.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:turkeysh_smart_home/Helpers/setting_helper_repo.dart';
import 'package:turkeysh_smart_home/Utils/app_tables_names.dart';
import 'package:turkeysh_smart_home/Views/base/custom_snackbar.dart';
import 'package:turkeysh_smart_home/data/model/db_models/board_type_detail_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/board_type_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/board_with_board_type.dart';
import 'package:turkeysh_smart_home/data/model/db_models/device_kind_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/dimmer_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/motion_detector_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/relay_1_time_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/relay_3_time_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/sensor_detection_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/sensor_setter_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/sensor_type_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/setting_entity.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/board_with_detail_device_kind.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/device_kinds_unique.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/my_time.dart';
import '../data/model/db_models/boards_model_entity.dart';
import '../data/model/db_models/device_entity.dart';
import '../data/model/db_models/room_model_entity.dart';

class DatabaseHelper {
  DatabaseHelper._privateConstructor();

  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();
  static Database? _database;

  Future<Database> get database async => _database ??= await _initDatabase();

  Future<Database> _initDatabase() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, 'turkeysh.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future _onCreate(Database db, int version) async {
    Batch batch = db.batch();

    ///boards Table
    batch.execute('''
      create table ${AppTableNames.boardsTbl}
    (id         integer not null
        constraint boards_pk
            primary key autoincrement,
    board_name varchar not null,
    sms_controller_board_id integer,
    wifi_controller_board_id integer,
    board_type integer,
    unique_id     integer,
    created_at    integer,
    updated_at    integer,
    active        integer);
create unique index boards_id_uindex
    on ${AppTableNames.boardsTbl} (id);
      ''');

    ///boardType Table
    batch.execute('''
      create table ${AppTableNames.boardTypeTbl}
    (id         integer not null
        constraint board_type_pk
            primary key autoincrement,
    board_type_name varchar not null,
    board_type_input integer,
    board_type_code varchar,
    created_at    integer,
    updated_at    integer,
    active        integer);
create unique index board_type_id_uindex
    on ${AppTableNames.boardTypeTbl} (id);
      ''');

    ///boardTypeDetail Table
    batch.execute('''
      create table ${AppTableNames.boardTypeDetailTbl}
    (id         integer not null
        constraint board_type_detail_pk
            primary key autoincrement,
    board_type_id integer,
    device_kind_id     integer,
    num_kind     integer,
    created_at    integer,
    updated_at    integer,
    active        integer);
create unique index board_type_detail_id_uindex
    on ${AppTableNames.boardTypeDetailTbl} (id);
      ''');

    ///Dimmer Table
    batch.execute('''
      create table ${AppTableNames.dimmerTbl}
    (id         integer not null
        constraint dimmer_pk
            primary key autoincrement,
    board_id   integer not null
        references ${AppTableNames.boardsTbl}
            on update cascade,
    device_id integer,
    unique_id integer,
    name     varchar,
    is_on     integer,
    value     integer,
    created_at    integer,
    updated_at    integer,
    active        integer);
create unique index dimmer_id_uindex
    on ${AppTableNames.dimmerTbl} (id);
      ''');

    ///setting Table
    batch.execute('''
      create table ${AppTableNames.settingsTbl}
    (id         integer not null
        constraint settings_pk
            primary key autoincrement,
    setting_name varchar not null,
    value integer,
    board_id integer,
    unique_id     integer,
    created_at    integer,
    updated_at    integer,
    active        integer);
create unique index settings_id_uindex
    on  ${AppTableNames.settingsTbl} (id);
      ''');

    ///rooms Table
    batch.execute('''
        create table ${AppTableNames.roomsTbl}
    (id        integer not null
        constraint rooms_pk
            primary key autoincrement,
    room_name varchar not null,
    room_image varchar,
    created_at    integer,
    updated_at    integer,
    active        integer);
create unique index rooms_id_uindex
    on ${AppTableNames.roomsTbl} (id);
        ''');

    ///device_kind Table device_kind
    batch.execute('''
create table device_kind
    (id          integer not null
        constraint device_kind_pk
            primary key autoincrement,
    device_kind varchar,
    device_kind_icon varchar,
    device_kind_tbl_name varchar,
    output integer,
    created_at    integer,
    updated_at    integer,
    active        integer);
create unique index device_kind_id_uindex
    on device_kind (id);
        ''');

    ///relays-3-time Table
    batch.execute('''
create table ${AppTableNames.relay3TimesTbl}
    (id         integer not null
        constraint relay_3_time_pk
            primary key autoincrement,
    name varchar,
    is_on integer,
    unique_id integer,
    board_id   integer not null
        references ${AppTableNames.boardsTbl}
            on update cascade,
    device_id integer,
    time1 varchar,
    time2 varchar,
    time3 varchar,
    created_at    integer,
    updated_at    integer,
    active        integer);
create unique index relay3_time_id_uindex
    on ${AppTableNames.relay3TimesTbl} (id);        
        ''');

    ///Todo In here we must define on or off time...
    ///relays-1-time Table
    batch.execute('''
create table ${AppTableNames.relay1TimesTbl}
    (id         integer not null
        constraint relay_1_time_pk
            primary key autoincrement,
    name varchar,
    is_on integer,
    unique_id integer,
    board_id   integer not null
        references ${AppTableNames.boardsTbl}
            on update cascade,
    device_id integer,
    time1 varchar,
    created_at    integer,
    updated_at    integer,
    active        integer);
create unique index relay_1_time_id_uindex
    on ${AppTableNames.relay1TimesTbl} (id);        
        ''');
//TOdo inhere we must define time on with off
    ///motion_detector Table
    batch.execute('''
create table ${AppTableNames.motionDetectorTbl}
    (id         integer not null
        constraint motion_detector_pk
            primary key autoincrement,
    name varchar,
    is_on integer,
    unique_id integer,
    board_id   integer not null
        references ${AppTableNames.boardsTbl}
            on update cascade,
    device_id integer,
    created_at    integer,
    updated_at    integer,
    active        integer);
create unique index relays_id_uindex
    on ${AppTableNames.motionDetectorTbl} (id);        
        ''');

    ///Sensor type
    batch.execute('''
create table ${AppTableNames.sensorTypeTbl}
    (id         integer not null
        constraint sensor_type_pk
            primary key autoincrement,
    name varchar,
    sensor_tbl_name varchar,
    min integer,
    max integer,
    unit varchar,
    created_at    integer,
    updated_at    integer,
    active        integer);
create unique index sensor_type_id_uindex
    on ${AppTableNames.sensorTypeTbl} (id);        
        ''');

    ///temp_detector Table
    batch.execute('''
create table ${AppTableNames.tempDetectorTbl}
    (id         integer not null
        constraint temp_detector_pk
            primary key autoincrement,
    name varchar,
    sensor_type_id integer,
    is_on integer,
    unique_id integer,
    board_id   integer not null
        references ${AppTableNames.boardsTbl}
            on update cascade,
    device_id integer,
    value integer,
    unit varchar,
    created_at    integer,
    updated_at    integer,
    active        integer);
create unique index temp_detector_id_uindex
    on ${AppTableNames.tempDetectorTbl} (id);        
        ''');

    ///soil_detector Table
    batch.execute('''
create table ${AppTableNames.soilDetectionTbl}
    (id         integer not null
        constraint soil_detector_pk
            primary key autoincrement,
    name varchar,
    sensor_type_id integer,
    is_on integer,
    unique_id integer,
    board_id   integer not null
        references ${AppTableNames.boardsTbl}
            on update cascade,
    device_id integer,
    value integer,
    unit varchar,
    created_at    integer,
    updated_at    integer,
    active        integer);
create unique index soil_detector_id_uindex
    on ${AppTableNames.soilDetectionTbl} (id);        
        ''');

    ///humidity_detector Table
    batch.execute('''
create table ${AppTableNames.humidityDetectionTbl}
    (id         integer not null
        constraint humid_detector_pk
            primary key autoincrement,
    name varchar,
    sensor_type_id integer,
    is_on integer,
    unique_id integer,
    board_id   integer not null
        references ${AppTableNames.boardsTbl}
            on update cascade,
    device_id integer,
    value integer,
    unit varchar,
    created_at    integer,
    updated_at    integer,
    active        integer);
create unique index humid_detector_id_uindex
    on ${AppTableNames.humidityDetectionTbl} (id);        
        ''');

    ///gas_detector Table
    batch.execute('''
create table ${AppTableNames.gasDetectionTbl}
    (id         integer not null
        constraint gas_detector_pk
            primary key autoincrement,
    name varchar,
    sensor_type_id integer,
    is_on integer,
    unique_id integer,
    board_id   integer not null
        references ${AppTableNames.boardsTbl}
            on update cascade,
    device_id integer,
    value integer,
    unit varchar,
    created_at    integer,
    updated_at    integer,
    active        integer);
create unique index temp_detector_id_uindex
    on ${AppTableNames.gasDetectionTbl} (id);        
        ''');

    ///sensor_setter Table
    batch.execute('''
create table ${AppTableNames.sensorSetterTbl}
    (id         integer not null
        constraint temp_setter_pk
            primary key autoincrement,
    name varchar,
    is_on integer,
    unique_id integer,
    input_board_id integer,
    sensor_type_id integer,
    sensor_min integer,
    sensor_min_siren integer,
    sensor_max integer,
    sensor_max_siren integer,
    sensor_tolerance integer,
    sensor_detector_ids varchar,
    sensor_min_devices varchar,
    sensor_max_devices varchar,
    formula varchar,
    created_at    integer,
    updated_at    integer,
    active        integer);
create unique index sensor_setter_id_uindex
    on ${AppTableNames.sensorSetterTbl} (id);        
        ''');

    ///devices Table
    batch.execute('''
        create table ${AppTableNames.devicesTbl}
    (id          integer not null
        constraint devices_pk
            primary key autoincrement,
    device_name varchar not null,
    room_id     integer not null
        references rooms
            on update cascade,
    last_state  varchar,
    device_kind_id integer,
    device_kind_id_id    integer,
    created_at    integer,
    updated_at    integer,
    active        integer);
create unique index devices_id_uindex
    on ${AppTableNames.devicesTbl} (id);
        ''');

    ///scenario table
    batch.execute('''
    create table ${AppTableNames.scenariosTbl}
    (id            integer
        constraint scenarios_pk
            primary key autoincrement,
    scenario_name varchar(200),
    created_at    integer,
    updated_at    integer,
    active        integer);
    ''');

    ///Scenario Device Table
    batch.execute('''
    create table ${AppTableNames.scenariosDetailsTbl}
    (id          integer
        constraint scenario_device_pk
            primary key autoincrement,
    device_id   integer
        references devices
            on update cascade,
    scenario_id integer
        references scenarios
            on update cascade,
    status      varchar,
    created_at  integer,
    updated_at  integer,
    active        integer);
create unique index scenario_device_id_uindex
    on ${AppTableNames.scenariosDetailsTbl} (id);
    ''');

    ///SMS Login Table
    batch.execute('''
    create table ${AppTableNames.smsLoginTbl}
    (id          integer
        constraint ${AppTableNames.smsLoginTbl}_pk
            primary key autoincrement,
    board_id   integer
        references ${AppTableNames.boardsTbl}
            on update cascade,
    number varchar,
    password varchar,
    created_at  integer,
    updated_at  integer,
    active        integer);
create unique index ${AppTableNames.smsLoginTbl}_id_uindex
    on ${AppTableNames.smsLoginTbl} (id);
    ''');

    ///SMS Contacts Table
    batch.execute('''
    create table ${AppTableNames.smsContactsTbl}
    (id          integer
        constraint ${AppTableNames.smsContactsTbl}_pk
            primary key autoincrement,
    unique_id   integer,
    board_id integer
     references ${AppTableNames.boardsTbl}
            on update cascade,
    phone_number varchar,
    name varchar,
    call integer,
    sms integer,
    created_at  integer,
    updated_at  integer,
    active        integer);
create unique index ${AppTableNames.smsContactsTbl}_id_uindex
    on ${AppTableNames.smsContactsTbl} (id);
    ''');

    ///SMS send Table
    batch.execute('''
    create table ${AppTableNames.smsSendTbl}
    (id          integer
        constraint ${AppTableNames.smsSendTbl}_pk
            primary key autoincrement,
    unique_id   integer,
    board_gsm varchar,
    phone_number varchar,
    sms_content varchar,
    query_txt varchar,
    send integer,
    time_send integer,
    callback integer,
    time_callback integer,
    run_query integer,
    time_query integer,
    created_at  integer,
    updated_at  integer,
    active integer);
create unique index ${AppTableNames.smsSendTbl}_id_uindex
    on ${AppTableNames.smsSendTbl} (id);
    ''');
    await batch.commit();
  }

  Future<bool> initData() async {
    bool result = true;
    Database db = await instance.database;
    var setting1 = await db.query(AppTableNames.settingsTbl);
    if (setting1.isEmpty) {
      result = result && await writeDeviceKind();
      //debugPrint('step 2 complete');
      result = result && await writeSensorType();
      // debugPrint('step 3 complete');
      result = result && await writeBoardTypeAndDetail();
      // debugPrint('step 4 complete');
    }
    return result;
  }

  // Database Queries
  Future<bool> writeDeviceKind() async {
    Database db = await instance.database;
    List<Map<String, dynamic>> values = [];
    values.add(DeviceKindEntity(
      deviceKind: AppTableNames.relay3TimesTbl.tr,
      deviceKindIcon: '',
      output: true,
      active: true,
      deviceKindTblName: AppTableNames.relay3TimesTbl,
      createdAt: DateTime
          .now()
          .millisecondsSinceEpoch,
      updatedAt: DateTime
          .now()
          .millisecondsSinceEpoch,
    ).toJson());
    values.add(DeviceKindEntity(
      deviceKind: AppTableNames.relay1TimesTbl.tr,
      deviceKindIcon: '',
      active: true,
      output: true,
      deviceKindTblName: AppTableNames.relay1TimesTbl,
      createdAt: DateTime
          .now()
          .millisecondsSinceEpoch,
      updatedAt: DateTime
          .now()
          .millisecondsSinceEpoch,
    ).toJson());
    values.add(DeviceKindEntity(
      deviceKind: AppTableNames.tempDetectorTbl.tr,
      active: true,
      deviceKindIcon: '',
      output: false,
      deviceKindTblName: AppTableNames.tempDetectorTbl,
      createdAt: DateTime
          .now()
          .millisecondsSinceEpoch,
      updatedAt: DateTime
          .now()
          .millisecondsSinceEpoch,
    ).toJson());
    values.add(DeviceKindEntity(
      deviceKind: AppTableNames.gasDetectionTbl.tr,
      active: true,
      output: false,
      deviceKindIcon: '',
      deviceKindTblName: AppTableNames.gasDetectionTbl,
      createdAt: DateTime
          .now()
          .millisecondsSinceEpoch,
      updatedAt: DateTime
          .now()
          .millisecondsSinceEpoch,
    ).toJson());
    values.add(DeviceKindEntity(
      deviceKind: AppTableNames.humidityDetectionTbl.tr,
      active: true,
      output: false,
      deviceKindIcon: '',
      deviceKindTblName: AppTableNames.humidityDetectionTbl,
      createdAt: DateTime
          .now()
          .millisecondsSinceEpoch,
      updatedAt: DateTime
          .now()
          .millisecondsSinceEpoch,
    ).toJson());
    values.add(DeviceKindEntity(
      deviceKind: AppTableNames.soilDetectionTbl.tr,
      active: true,
      deviceKindIcon: '',
      output: false,
      deviceKindTblName: AppTableNames.soilDetectionTbl,
      createdAt: DateTime
          .now()
          .millisecondsSinceEpoch,
      updatedAt: DateTime
          .now()
          .millisecondsSinceEpoch,
    ).toJson());
    values.add(DeviceKindEntity(
      deviceKind: AppTableNames.motionDetectorTbl.tr,
      active: true,
      output: true,
      deviceKindIcon: '',
      deviceKindTblName: AppTableNames.motionDetectorTbl,
      createdAt: DateTime
          .now()
          .millisecondsSinceEpoch,
      updatedAt: DateTime
          .now()
          .millisecondsSinceEpoch,
    ).toJson());
    values.add(DeviceKindEntity(
      deviceKind: AppTableNames.dimmerTbl.tr,
      output: true,
      active: true,
      deviceKindIcon: '',
      deviceKindTblName: AppTableNames.dimmerTbl,
      createdAt: DateTime
          .now()
          .millisecondsSinceEpoch,
      updatedAt: DateTime
          .now()
          .millisecondsSinceEpoch,
    ).toJson());
    bool result = true;
    for (var value in values) {
      ////debugPrint(value.toString());
      result =
          result && await db.insert(AppTableNames.deviceKindsTbl, value) > 0;
    }
    return result;
  }

  Future<bool> writeBoardTypeAndDetail() async {
    Database db = await instance.database;
    bool result = true;
    BoardTypeEntity boardTypeEntity = BoardTypeEntity(
      active: true,
      boardTypeInput: 1,
      boardTypeName: 'TSH-2022',
      createdAt: DateTime
          .now()
          .millisecondsSinceEpoch,
      updatedAt: DateTime
          .now()
          .millisecondsSinceEpoch,
    );
    int boardTypeId =
    await db.insert(AppTableNames.boardTypeTbl, boardTypeEntity.toJson());
    result = result && boardTypeId > 0;
    int deviceKindId = await getActiveDeviceKindId(
        AppTableNames.relay3TimesTbl);
    if (deviceKindId != 0) {
      BoardTypeDetailEntity relay3Time = BoardTypeDetailEntity(
          active: true,
          createdAt: DateTime
              .now()
              .millisecondsSinceEpoch,
          updatedAt: DateTime
              .now()
              .millisecondsSinceEpoch,
          boardTypeId: boardTypeId,
          deviceKindId: deviceKindId,
          numKind: 2);
      result = result &&
          (await db.insert(
              AppTableNames.boardTypeDetailTbl, relay3Time.toJson()) >
              0);
    }
    deviceKindId = await getActiveDeviceKindId(AppTableNames.motionDetectorTbl);
    if (deviceKindId != 0) {
      BoardTypeDetailEntity motionDetectorEntity = BoardTypeDetailEntity(
          active: true,
          createdAt: DateTime
              .now()
              .millisecondsSinceEpoch,
          updatedAt: DateTime
              .now()
              .millisecondsSinceEpoch,
          boardTypeId: boardTypeId,
          deviceKindId: deviceKindId,
          numKind: 7);
      result = result &&
          (await db.insert(AppTableNames.boardTypeDetailTbl,
              motionDetectorEntity.toJson()) >
              0);
    }
    boardTypeEntity = BoardTypeEntity(
      active: true,
      boardTypeInput: 0,
      boardTypeName: 'TSH-6012',
      createdAt: DateTime
          .now()
          .millisecondsSinceEpoch,
      updatedAt: DateTime
          .now()
          .millisecondsSinceEpoch,
    );
    boardTypeId =
    await db.insert(AppTableNames.boardTypeTbl, boardTypeEntity.toJson());
    result = result && (boardTypeId > 0);
    deviceKindId = await getActiveDeviceKindId(AppTableNames.relay1TimesTbl);
    if (deviceKindId != 0) {
      BoardTypeDetailEntity relay1time = BoardTypeDetailEntity(
          active: true,
          createdAt: DateTime
              .now()
              .millisecondsSinceEpoch,
          updatedAt: DateTime
              .now()
              .millisecondsSinceEpoch,
          boardTypeId: boardTypeId,
          deviceKindId: deviceKindId,
          numKind: 12);
      result = result &&
          (await db.insert(
              AppTableNames.boardTypeDetailTbl, relay1time.toJson()) >
              0);
    }

    ///TSH-4022
    boardTypeEntity = BoardTypeEntity(
      active: true,
      boardTypeName: 'TSH-4022',
      createdAt: DateTime
          .now()
          .millisecondsSinceEpoch,
      updatedAt: DateTime
          .now()
          .millisecondsSinceEpoch,
    );
    boardTypeId =
    await db.insert(AppTableNames.boardTypeTbl, boardTypeEntity.toJson());
    result = result && (boardTypeId > 0);

    ///TSH-8022
    boardTypeEntity = BoardTypeEntity(
      active: true,
      boardTypeInput: 1,
      boardTypeName: 'TSH-8022',
      createdAt: DateTime
          .now()
          .millisecondsSinceEpoch,
      updatedAt: DateTime
          .now()
          .millisecondsSinceEpoch,
    );
    boardTypeId =
    await db.insert(AppTableNames.boardTypeTbl, boardTypeEntity.toJson());
    result = result && (boardTypeId > 0);

    ///Dimmer Board
    boardTypeEntity = BoardTypeEntity(
      active: true,
      boardTypeInput: 0,
      boardTypeName: 'Dimmer',
      createdAt: DateTime
          .now()
          .millisecondsSinceEpoch,
      updatedAt: DateTime
          .now()
          .millisecondsSinceEpoch,
    );
    boardTypeId =
    await db.insert(AppTableNames.boardTypeTbl, boardTypeEntity.toJson());
    result = result && (boardTypeId > 0);
    deviceKindId = await getActiveDeviceKindId(AppTableNames.dimmerTbl);
    if (deviceKindId != 0) {
      BoardTypeDetailEntity dimmer = BoardTypeDetailEntity(
          active: true,
          createdAt: DateTime
              .now()
              .millisecondsSinceEpoch,
          updatedAt: DateTime
              .now()
              .millisecondsSinceEpoch,
          boardTypeId: boardTypeId,
          deviceKindId: deviceKindId,
          numKind: 1);
      result = result &&
          (await db.insert(AppTableNames.boardTypeDetailTbl, dimmer.toJson()) >
              0);
    }

    ///Sensor Board
    boardTypeEntity = BoardTypeEntity(
      active: true,
      boardTypeInput: 0,
      boardTypeName: 'Sensors',
      createdAt: DateTime
          .now()
          .millisecondsSinceEpoch,
      updatedAt: DateTime
          .now()
          .millisecondsSinceEpoch,
    );
    boardTypeId =
    await db.insert(AppTableNames.boardTypeTbl, boardTypeEntity.toJson());
    result = result && (boardTypeId > 0);
    deviceKindId = await getActiveDeviceKindId(AppTableNames.tempDetectorTbl);
    if (deviceKindId != 0) {
      BoardTypeDetailEntity sensor = BoardTypeDetailEntity(
          active: true,
          createdAt: DateTime
              .now()
              .millisecondsSinceEpoch,
          updatedAt: DateTime
              .now()
              .millisecondsSinceEpoch,
          boardTypeId: boardTypeId,
          deviceKindId: deviceKindId,
          numKind: 1);
      result = result &&
          (await db.insert(AppTableNames.boardTypeDetailTbl, sensor.toJson()) >
              0);
    }
    deviceKindId = await getActiveDeviceKindId(AppTableNames.soilDetectionTbl);
    if (deviceKindId != 0) {
      BoardTypeDetailEntity sensor = BoardTypeDetailEntity(
          active: true,
          createdAt: DateTime
              .now()
              .millisecondsSinceEpoch,
          updatedAt: DateTime
              .now()
              .millisecondsSinceEpoch,
          boardTypeId: boardTypeId,
          deviceKindId: deviceKindId,
          numKind: 1);
      result = result &&
          (await db.insert(AppTableNames.boardTypeDetailTbl, sensor.toJson()) >
              0);
    }
    deviceKindId = await getActiveDeviceKindId(AppTableNames.gasDetectionTbl);
    if (deviceKindId != 0) {
      BoardTypeDetailEntity sensor = BoardTypeDetailEntity(
          active: true,
          createdAt: DateTime
              .now()
              .millisecondsSinceEpoch,
          updatedAt: DateTime
              .now()
              .millisecondsSinceEpoch,
          boardTypeId: boardTypeId,
          deviceKindId: deviceKindId,
          numKind: 1);
      result = result &&
          (await db.insert(AppTableNames.boardTypeDetailTbl, sensor.toJson()) >
              0);
    }
    deviceKindId =
    await getActiveDeviceKindId(AppTableNames.humidityDetectionTbl);
    if (deviceKindId != 0) {
      BoardTypeDetailEntity sensor = BoardTypeDetailEntity(
          active: true,
          createdAt: DateTime
              .now()
              .millisecondsSinceEpoch,
          updatedAt: DateTime
              .now()
              .millisecondsSinceEpoch,
          boardTypeId: boardTypeId,
          deviceKindId: deviceKindId,
          numKind: 1);
      result = result &&
          (await db.insert(AppTableNames.boardTypeDetailTbl, sensor.toJson()) >
              0);
    }
    return result;
  }

  Future<bool> writeSensorType() async {
    Database db = await instance.database;
    List<Map<String, dynamic>> values = [];
    values.add(SensorTypeModel(
        active: true,
        createdAt: DateTime
            .now()
            .millisecondsSinceEpoch,
        updatedAt: DateTime
            .now()
            .millisecondsSinceEpoch,
        name: 'soil'.tr,
        sensorTblName: AppTableNames.soilDetectionTbl,
        max: 1,
        min: 0,
        unit: '')
        .toJson());
    values.add(SensorTypeModel(
        active: true,
        createdAt: DateTime
            .now()
            .millisecondsSinceEpoch,
        updatedAt: DateTime
            .now()
            .millisecondsSinceEpoch,
        name: 'temperature',
        sensorTblName: AppTableNames.tempDetectorTbl,
        max: 99,
        min: 0,
        unit: 'celsius')
        .toJson());
    values.add(SensorTypeModel(
        active: true,
        createdAt: DateTime
            .now()
            .millisecondsSinceEpoch,
        updatedAt: DateTime
            .now()
            .millisecondsSinceEpoch,
        name: 'humidity',
        sensorTblName: AppTableNames.humidityDetectionTbl,
        max: 99,
        min: 0,
        unit: 'percent')
        .toJson());
    values.add(SensorTypeModel(
        active: true,
        createdAt: DateTime
            .now()
            .millisecondsSinceEpoch,
        updatedAt: DateTime
            .now()
            .millisecondsSinceEpoch,
        name: 'gas',
        sensorTblName: AppTableNames.gasDetectionTbl,
        max: 99,
        min: 0,
        unit: 'percent')
        .toJson());
    bool result = true;
    for (var value in values) {
      ////debugPrint(value.toString());
      result =
          result && await db.insert(AppTableNames.sensorTypeTbl, value) > 0;
    }
    return result;
  }

  Future<String> getTableDeviceKind(int deviceKindId) async {
    Database db = await instance.database;
    var deviceKinds = await db.query(AppTableNames.deviceKindsTbl,
        where: 'id=?', whereArgs: [deviceKindId]);
    List<DeviceKindEntity> deviceKindsList = deviceKinds.isNotEmpty
        ? deviceKinds.map((e) => DeviceKindEntity.fromJson(e)).toList()
        : [];
    if (deviceKindsList == []) {
      return '';
    } else {
      return deviceKindsList[0].deviceKindTblName!;
    }
  }

  Future<int> getActiveDeviceKindId(String deviceKindName) async {
    Database db = await instance.database;
    var deviceKinds = await db.query(AppTableNames.deviceKindsTbl,
        where: 'device_kind_tbl_name=? and active=?',
        whereArgs: [deviceKindName, 1]);
    List<DeviceKindEntity> deviceKindsList = deviceKinds.isNotEmpty
        ? deviceKinds.map((e) => DeviceKindEntity.fromJson(e)).toList()
        : [];
    if (deviceKindsList == []) {
      return 0;
    } else {
      return deviceKindsList[0].id!;
    }
  }

  Future<List<DeviceModelEntity>> getDevices() async {
    Database db = await instance.database;
    var devices = await db.query(AppTableNames.devicesTbl, orderBy: 'id');
    List<DeviceModelEntity> deviceList = devices.isNotEmpty
        ? devices.map((e) => DeviceModelEntity.fromJson(e)).toList()
        : [];
    return deviceList;
  }

  Future<List<RoomModelEntity>> getActiveRooms() async {
    Database db = await instance.database;
    var rooms = await db
        .query(AppTableNames.roomsTbl, where: 'active =?', whereArgs: [1]);
    List<RoomModelEntity> roomsList = rooms.isNotEmpty
        ? rooms.map((e) => RoomModelEntity.fromJson(e)).toList()
        : [];
    return roomsList;
  }

  Future<int> deleteRoomById(int id) async {
    Database db = await instance.database;
    RoomModelEntity? roomModelEntity = await getRoomById(id);
    if (roomModelEntity != null) {
      List<DeviceModelEntity> devices = await getActiveDevicesOfRoom(id);
      if (devices.isEmpty) {
        roomModelEntity.active = false;
        return await db.update(AppTableNames.roomsTbl, roomModelEntity.toJson(),
            where: 'id=?', whereArgs: [id]);
      } else {
        showCustomSnackBar('room_has_active_device'.tr);
      }
    }
    return 0;
  }

  Future<int> updateRoomById(int id, String roomName, String roomImage) async {
    //showCustomSnackBar('You Are Here');
    Database db = await instance.database;
    RoomModelEntity? oldRoom = await getRoomById(id);
    if (oldRoom != null) {
      oldRoom.roomName = roomName;
      oldRoom.roomImage = roomImage;
      Map<String, dynamic> roomModelEntity = oldRoom.toJson();
      return await db.update(AppTableNames.roomsTbl, roomModelEntity,
          where: 'id=?', whereArgs: [id]);
    } else {
      return 0;
    }
  }

  Future<RoomModelEntity?> getRoomById(int roomId) async {
    Database db = await instance.database;
    var _rooms = await db
        .query(AppTableNames.roomsTbl, where: 'id=?', whereArgs: [roomId]);
    List<RoomModelEntity> roomsList = _rooms.isNotEmpty
        ? _rooms.map((e) => RoomModelEntity.fromJson(e)).toList()
        : [];
    return roomsList == [] ? null : roomsList[0];
  }

  Future<int> insertRoom(String roomName, String roomImage) async {
    Map<String, dynamic> roomModelEntity = RoomModelEntity(
        roomName: roomName,
        roomImage: roomImage,
        active: true,
        createdAt: DateTime
            .now()
            .millisecondsSinceEpoch,
        updatedAt: DateTime
            .now()
            .millisecondsSinceEpoch)
        .toJson();
    Database db = await instance.database;
    return await db.insert(AppTableNames.roomsTbl, roomModelEntity);
  }

  Future<int> insertBoards(String boardName, int boardTypeId, int? gsmInput,
      int? wifiInput) async {
    Map<String, dynamic> boardModel = BoardsModelEntity(
        smsControllerBoardId: gsmInput,
        wifiControllerBoardId: wifiInput,
        boardName: boardName,
        uniqueID: await getUniqueId(AppTableNames.boardsTbl,
            categoryName: 'board_type', categoryValue: boardTypeId),
        boardType: boardTypeId,
        updatedAt: DateTime
            .now()
            .millisecondsSinceEpoch,
        createdAt: DateTime
            .now()
            .millisecondsSinceEpoch,
        active: true)
        .toJson();
    Database db = await instance.database;
    int _boardId = await db.insert(AppTableNames.boardsTbl, boardModel);
    await SettingHelperRepo.instance.insertGsmLoginIfIs(_boardId);
    await SettingHelperRepo.instance.insertGsmContactIfIs(_boardId);
    await SettingHelperRepo.instance.writeSettingsOfGSMBoardIfIs(_boardId);
    return await insertBoardDetComponents(
        await getBoardTypeDetails(boardTypeId), _boardId, boardTypeId)
        ? 1
        : 0;
  }

  Future<List<BoardTypeDetailEntity>> getBoardTypeDetails(
      int boardTypeId) async {
    Database db = await instance.database;
    var _boardTypeDetails = await db.query(AppTableNames.boardTypeDetailTbl,
        where: 'board_type_id=?', whereArgs: [boardTypeId]);
    List<BoardTypeDetailEntity> boardTypeDetails = _boardTypeDetails.isNotEmpty
        ? _boardTypeDetails.map((e) => BoardTypeDetailEntity.fromJson(e))
        .toList()
        : [];
    return boardTypeDetails;
  }

  Future<bool> canRelay1Time() async {
    Database db = await instance.database;
    var relay1Time = await db
        .query(AppTableNames.relay1TimesTbl, where: 'active=?', whereArgs: [1]);
    return relay1Time.isNotEmpty;
  }

  Future<bool> insertBoardDetComponents(
      List<BoardTypeDetailEntity> boardTypeDetails,
      int boardId,
      int boardTypeId) async {
    Database db = await instance.database;
    bool result = true;
/*    BoardTypeEntity? boardType = await getBoardTypeById(boardTypeId);
    bool canRelay = await canRelay1Time();*/
    for (BoardTypeDetailEntity boardTypeDetailEntity in boardTypeDetails) {
      for (int i = 0; i < boardTypeDetailEntity.numKind!; i++) {
        String tblName =
        await getTableDeviceKind(boardTypeDetailEntity.deviceKindId!);
        Map<String, dynamic>? inputJson =
        await createDefaultJson(tblName, boardId);
        result = result && await db.insert(tblName, inputJson!) > 0;
      }
    }
    return result;
  }

  Future<BoardTypeEntity?> getBoardTypeById(int boardTypeId) async {
    Database db = await instance.database;
    var _boardType = await db.query(AppTableNames.boardTypeTbl,
        where: 'id=? and active=?', whereArgs: [boardTypeId, 1]);
    return _boardType.isNotEmpty
        ? _boardType.map((e) => BoardTypeEntity.fromJson(e)).toList()[0]
        : null;
  }

  Future<int> getUniqueId(String tblName,
      {String? categoryName, var categoryValue}) async {
    Database db = await instance.database;
    List<Map<String, Object?>> unique;
    if (tblName == AppTableNames.relay3TimesTbl ||
        tblName == AppTableNames.motionDetectorTbl) {
      List<Map<String, Object?>> unique2;
      if (categoryName == null) {
        unique = await db.rawQuery(
            'Select Max(unique_id) as max_unique from ${AppTableNames
                .relay3TimesTbl} where active=?',
            [1]);
        unique2 = await db.rawQuery(
            'Select Max(unique_id) as max_unique from ${AppTableNames
                .motionDetectorTbl} where active=?',
            [1]);
      } else {
        unique = await db.rawQuery(
            'Select Max(unique_id) as max_unique from ${AppTableNames
                .relay3TimesTbl} where active=? and $categoryName=?',
            [1, categoryValue]);
        unique2 = await db.rawQuery(
            'Select Max(unique_id) as max_unique from ${AppTableNames
                .motionDetectorTbl} where active=? and $categoryName=?',
            [1, categoryValue]);
      }
      int maxUnique1 = unique.isNotEmpty
          ? unique.map((e) {
        return e['max_unique'] == null
            ? 0
            : int.parse(e['max_unique'].toString());
      }).toList()[0]
          : 0;
      int maxUnique2 = unique.isNotEmpty
          ? unique2.map((e) {
        return e['max_unique'] == null
            ? 0
            : int.parse(e['max_unique'].toString());
      }).toList()[0]
          : 0;
      return math.max(maxUnique1, maxUnique2) + 1;
    } else {
      if (categoryName == null) {
        unique = await db.rawQuery(
            'Select Max(unique_id) as max_unique from $tblName where active=?',
            [1]);
      } else {
        unique = await db.rawQuery(
            'Select Max(unique_id) as max_unique from $tblName where active=? and $categoryName=?',
            [1, categoryValue]);
      }
      int maxUnique = unique.isNotEmpty
          ? unique.map((e) {
        return e['max_unique'] == null
            ? 0
            : int.parse(e['max_unique'].toString());
      }).toList()[0]
          : 0;
      return maxUnique + 1;
    }
  }

  Future<Map<String, dynamic>?> createDefaultJson(String tblName,
      int boardId) async {
    switch (tblName) {
      case AppTableNames.dimmerTbl:
        {
          return DimmerEntity(
            value: 70,
            active: true,
            boardId: boardId,
            name: tblName.tr +
                (await getUniqueId(tblName,
                    categoryName: 'board_id', categoryValue: boardId))
                    .toString(),
            uniqueId: await getUniqueId(tblName,
                categoryName: 'board_id', categoryValue: boardId),
            isOn: false,
            createdAt: DateTime
                .now()
                .millisecondsSinceEpoch,
            updatedAt: DateTime
                .now()
                .millisecondsSinceEpoch,
            deviceId: 0,
          ).toJson();
        }
      case AppTableNames.motionDetectorTbl:
        {
          return MotionDetectorEntity(
            deviceId: 0,
            createdAt: DateTime
                .now()
                .millisecondsSinceEpoch,
            updatedAt: DateTime
                .now()
                .millisecondsSinceEpoch,
            isOn: false,
            uniqueId: await getUniqueId(tblName,
                categoryName: 'board_id', categoryValue: boardId),
            name: tblName.tr +
                (await getUniqueId(tblName,
                    categoryName: 'board_id', categoryValue: boardId))
                    .toString(),
            boardId: boardId,
            active: true,
          ).toJson();
        }
      case AppTableNames.tempDetectorTbl:
        {
          return SensorDetectionEntity(
              deviceId: 0,
              sensorTypeId:
              await getSensorTypeId(AppTableNames.tempDetectorTbl),
              createdAt: DateTime
                  .now()
                  .millisecondsSinceEpoch,
              updatedAt: DateTime
                  .now()
                  .millisecondsSinceEpoch,
              isOn: false,
              value: 25,
              uniqueId: await getUniqueId(tblName,
                  categoryName: 'board_id', categoryValue: boardId),
              name: tblName.tr +
                  (await getUniqueId(tblName,
                      categoryName: 'board_id', categoryValue: boardId))
                      .toString(),
              boardId: boardId,
              active: true)
              .toJson();
        }
      case AppTableNames.gasDetectionTbl:
        {
          return SensorDetectionEntity(
              deviceId: 0,
              sensorTypeId:
              await getSensorTypeId(AppTableNames.gasDetectionTbl),
              createdAt: DateTime
                  .now()
                  .millisecondsSinceEpoch,
              updatedAt: DateTime
                  .now()
                  .millisecondsSinceEpoch,
              isOn: false,
              value: 0,
              uniqueId: await getUniqueId(tblName,
                  categoryName: 'board_id', categoryValue: boardId),
              name: tblName.tr +
                  (await getUniqueId(tblName,
                      categoryName: 'board_id', categoryValue: boardId))
                      .toString(),
              boardId: boardId,
              active: true)
              .toJson();
        }
      case AppTableNames.soilDetectionTbl:
        {
          return SensorDetectionEntity(
              deviceId: 0,
              sensorTypeId:
              await getSensorTypeId(AppTableNames.soilDetectionTbl),
              createdAt: DateTime
                  .now()
                  .millisecondsSinceEpoch,
              updatedAt: DateTime
                  .now()
                  .millisecondsSinceEpoch,
              isOn: false,
              value: 1,
              uniqueId: await getUniqueId(tblName,
                  categoryName: 'board_id', categoryValue: boardId),
              name: tblName.tr +
                  (await getUniqueId(tblName,
                      categoryName: 'board_id', categoryValue: boardId))
                      .toString(),
              boardId: boardId,
              active: true)
              .toJson();
        }
      case AppTableNames.humidityDetectionTbl:
        {
          return SensorDetectionEntity(
              deviceId: 0,
              sensorTypeId:
              await getSensorTypeId(AppTableNames.humidityDetectionTbl),
              createdAt: DateTime
                  .now()
                  .millisecondsSinceEpoch,
              updatedAt: DateTime
                  .now()
                  .millisecondsSinceEpoch,
              isOn: false,
              value: 55,
              uniqueId: await getUniqueId(tblName,
                  categoryName: 'board_id', categoryValue: boardId),
              name: tblName.tr +
                  (await getUniqueId(tblName,
                      categoryName: 'board_id', categoryValue: boardId))
                      .toString(),
              boardId: boardId,
              active: true)
              .toJson();
        }
      case AppTableNames.relay1TimesTbl:
        {
          return Relay1TimeEntity(
            boardId: boardId,
            time1: MyTime(days: []),
            name: tblName.tr +
                (await getUniqueId(tblName,
                    categoryName: 'board_id', categoryValue: boardId))
                    .toString(),
            deviceId: 0,
            active: true,
            uniqueId: await getUniqueId(tblName,
                categoryName: 'board_id', categoryValue: boardId),
            isOn: false,
            createdAt: DateTime
                .now()
                .millisecondsSinceEpoch,
            updatedAt: DateTime
                .now()
                .millisecondsSinceEpoch,
          ).toJson();
        }
      case AppTableNames.relay3TimesTbl:
        {
          var relay = Relay3TimeEntity(
            boardId: boardId,
            name: tblName.tr +
                (await getUniqueId(tblName,
                    categoryName: 'board_id', categoryValue: boardId))
                    .toString(),
            deviceId: 0,
            time1: MyTime(days: []),
            time2: MyTime(days: []),
            time3: MyTime(days: []),
            active: true,
            uniqueId: await getUniqueId(tblName,
                categoryName: 'board_id', categoryValue: boardId),
            isOn: false,
            createdAt: DateTime
                .now()
                .millisecondsSinceEpoch,
            updatedAt: DateTime
                .now()
                .millisecondsSinceEpoch,
          ).toJson();
          /*if (kDebugMode) {
            print(relay.toString());
          }*/
          return relay;
        }
    }
    return null;
  }

  Future<bool> checkUniqueId(String tableName, int uniqueId) async {
    Database db = await instance.database;
    var rows = await db.query(tableName,
        where: 'unique_id=? and active=?', whereArgs: [uniqueId, 1]);
    return rows.isEmpty;
  }

  /*Future<int> insertRelay(String relayName, int boardId, int relayKind,
      int uniqueId) async {
    Map<String, dynamic> relayModel = RelayModelEntity(
        boardId: boardId,
        relayName: relayName,
        relayKind: relayKind,
        uniqueId: uniqueId,
        updatedAt: DateTime
            .now()
            .millisecondsSinceEpoch,
        createdAt: DateTime
            .now()
            .millisecondsSinceEpoch,
        active: true)
        .toJson();
    Database db = await instance.database;
    return await db.insert('relays', relayModel);
  }
*/
  Future<int> insertDeviceKind(String deviceKind, String deviceKindIcon) async {
    Map<String, dynamic> deviceKindJson = DeviceKindEntity(
      deviceKind: deviceKind,
      deviceKindIcon: deviceKindIcon,
      active: true,
      createdAt: DateTime
          .now()
          .millisecondsSinceEpoch,
      updatedAt: DateTime
          .now()
          .millisecondsSinceEpoch,
    ).toJson();
    Database db = await instance.database;
    return await db.insert('device_kind', deviceKindJson);
  }

  Future<int> insertDevice(String deviceName, int deviceKindId,
      int deviceKindIdId, int roomId, String lastState) async {
    Map<String, dynamic> device = DeviceModelEntity(
        deviceName: deviceName,
        deviceKindId: deviceKindId,
        deviceKindIdId: deviceKindIdId,
        updatedAt: DateTime
            .now()
            .millisecondsSinceEpoch,
        createdAt: DateTime
            .now()
            .millisecondsSinceEpoch,
        active: true,
        //lastState: lastState,
        roomId: roomId)
        .toJson();
    Database db = await instance.database;
    int deviceId = await db.insert(AppTableNames.devicesTbl, device);
    await updateDeviceIdNode(deviceId, deviceKindId, deviceKindIdId);
    return deviceId > 0 ? deviceId : 0;
  }

  Future<void> updateDeviceIdNode(int deviceId, int deviceKindId,
      int deviceKindIdId) async {
    Database db = await instance.database;
    String deviceKindTblName = await instance.getTableDeviceKind(deviceKindId);
    var _nodes = await db
        .query(deviceKindTblName, where: 'id=?', whereArgs: [deviceKindIdId]);
    var _node = _nodes.first;
    Map<String, dynamic> map = Map<String, dynamic>.from(_node);
    map['device_id'] = deviceId;
    await db.update(deviceKindTblName, map,
        where: 'id=?', whereArgs: [deviceKindIdId]);
  }

  Future<List<DeviceModelEntity>> getActiveDevicesOfRoom(int roomId) async {
    Database db = await instance.database;
    var devices = await db.query(AppTableNames.devicesTbl,
        whereArgs: [roomId, 1], where: 'room_id=? and active=?');
    List<DeviceModelEntity> deviceList = devices.isNotEmpty
        ? devices.map((e) => DeviceModelEntity.fromJson(e)).toList()
        : [];
    return deviceList;
  }

  Future<List<BoardsModelEntity>> getActiveBoards() async {
    Database db = await instance.database;
    var boards = await db
        .query(AppTableNames.boardsTbl, where: 'active=?', whereArgs: [1]);
    List<BoardsModelEntity> boardsList = boards.isNotEmpty
        ? boards.map((e) => BoardsModelEntity.fromJson(e)).toList()
        : [];
    return boardsList;
  }

  Future<List<BoardWithBoardType>> getActiveBoardsWithBoardType() async {
    Database db = await instance.database;
    var boards = await db
        .query(AppTableNames.boardsTbl, where: 'active=?', whereArgs: [1]);
    List<BoardWithBoardType> boardsList = boards.isNotEmpty
        ? boards.map((e) {
      return BoardWithBoardType(
          boardsModelEntity: BoardsModelEntity.fromJson(e));
    }).toList()
        : [];
    if (boardsList != []) {
      for (var e in boardsList) {
        e.boardTypeEntity =
        await getBoardTypeById(e.boardsModelEntity.boardType!);
      }
    }
    //debugPrint('boards_with_cat:' + boardsList.toString());
    return boardsList;
  }

  Future<BoardsModelEntity?> getBoardById(int boardId) async {
    Database db = await instance.database;
    var _boards = await db
        .query(AppTableNames.boardsTbl, where: 'id=?', whereArgs: [boardId]);
    List<BoardsModelEntity> boardsList = _boards.isNotEmpty
        ? _boards.map((e) => BoardsModelEntity.fromJson(e)).toList()
        : [];
    return boardsList == [] ? null : boardsList[0];
  }

  Future<int> updateBoardById(int id, String boardName, int boardTypeId,
      int? gsmInput, int? wifiInput) async {
    //showCustomSnackBar('You Are Here');
    Database db = await instance.database;
    BoardsModelEntity? oldBoard = await getBoardById(id);
    if (oldBoard != null) {
      oldBoard.boardName = boardName;
      oldBoard.updatedAt = DateTime
          .now()
          .millisecondsSinceEpoch;
      oldBoard.smsControllerBoardId = gsmInput;
      oldBoard.wifiControllerBoardId = wifiInput;
      if (oldBoard.boardType != boardTypeId) {
        oldBoard.boardType = boardTypeId;
        await deleteBoardDetComponents(id);
        await insertBoardDetComponents(
            await getBoardTypeDetails(boardTypeId), id, boardTypeId);
        await SettingHelperRepo.instance.insertGsmLoginIfIs(id);
        await SettingHelperRepo.instance.insertGsmContactIfIs(id);
      }
      int result = await db.update(AppTableNames.boardsTbl, oldBoard.toJson(),
          where: 'id=?', whereArgs: [id]);
      return result;
    } else {
      return 0;
    }
  }

  Future<List<Relay1TimeEntity>> get1TimeRelaysOfBoardById(int boardId) async {
    Database db = await instance.database;
    var relays = await db.query(AppTableNames.relay1TimesTbl,
        where: 'board_id=? and active=?', whereArgs: [boardId, 1]);
    return relays.isNotEmpty
        ? relays.map((e) => Relay1TimeEntity.fromJson(e)).toList()
        : [];
  }

  Future<List<Relay3TimeEntity>> getActive3TimeRelaysOfBoardById(
      int boardId) async {
    Database db = await instance.database;
    var relays = await db.query(AppTableNames.relay3TimesTbl,
        where: 'board_id=? and active=?', whereArgs: [boardId, 1]);
    return relays.isNotEmpty
        ? relays.map((e) => Relay3TimeEntity.fromJson(e)).toList()
        : [];
  }

  Future<bool> deleteBoardsById(int id) async {
    Database db = await instance.database;
    BoardsModelEntity? oldValue = await getBoardById(id);
    if (oldValue == null) {
      return false;
    } else {
      await deleteBoardDetComponents(id);
      await SettingHelperRepo.instance.deleteGsmLoginOfBoard(boardId: id);
      await SettingHelperRepo.instance.deleteGsmContactsOfBoard(boardId: id);
      oldValue.active = false;
      oldValue.updatedAt = DateTime
          .now()
          .millisecondsSinceEpoch;
      return await db.update(AppTableNames.boardsTbl, oldValue.toJson(),
          whereArgs: [id], where: 'id=?') >
          0;
    }

    ///RELAYS FUNCTIONS
  }

  Future<int> insertRelay1TimeById(String relayName, String uniqueID,
      String boardId, bool isOn, String time1) async {
    //showCustomSnackBar('You Are Here');
    Database db = await instance.database;
    Map<String, dynamic> newRelay = Relay1TimeEntity(
      deviceId: 0,
      boardId: int.parse(boardId),
      name: relayName,
      uniqueId: int.parse(uniqueID),
      updatedAt: DateTime
          .now()
          .millisecondsSinceEpoch,
      createdAt: DateTime
          .now()
          .millisecondsSinceEpoch,
      active: true,
      isOn: isOn,
    ).toJson();
    return await db.insert(AppTableNames.relay1TimesTbl, newRelay);
  }

  Future<int> insertRelay3TimeById(String relayName, String uniqueID,
      String boardId, bool isOn, MyTime time1, MyTime time2,
      MyTime time3) async {
    //showCustomSnackBar('You Are Here');
    Database db = await instance.database;
    Map<String, dynamic> newRelay = Relay3TimeEntity(
        deviceId: 0,
        boardId: int.parse(boardId),
        name: relayName,
        uniqueId: int.parse(uniqueID),
        updatedAt: DateTime
            .now()
            .millisecondsSinceEpoch,
        createdAt: DateTime
            .now()
            .millisecondsSinceEpoch,
        active: true,
        isOn: isOn,
        time1: time1,
        time2: time2,
        time3: time3)
        .toJson();
    return await db.insert(AppTableNames.relay3TimesTbl, newRelay);
  }

  Future<Relay1TimeEntity?> getRelays1TimeById(int relayId) async {
    Database db = await instance.database;
    var _relay = await db
        .query(
        AppTableNames.relay1TimesTbl, where: 'id=?', whereArgs: [relayId]);
    List<Relay1TimeEntity> relayList = _relay.isNotEmpty
        ? _relay.map((e) => Relay1TimeEntity.fromJson(e)).toList()
        : [];
    return relayList == [] ? null : relayList[0];
  }

  Future<Relay3TimeEntity?> getRelays3TimeById(int relayId) async {
    Database db = await instance.database;
    var _relay = await db
        .query(
        AppTableNames.relay3TimesTbl, where: 'id=?', whereArgs: [relayId]);
    List<Relay3TimeEntity> relayList = _relay.isNotEmpty
        ? _relay.map((e) => Relay3TimeEntity.fromJson(e)).toList()
        : [];
    return relayList == [] ? null : relayList[0];
  }

  Future<bool> deleteRelay1TimeById(int id) async {
    Database db = await instance.database;
    Relay1TimeEntity? oldValue = await getRelays1TimeById(id);
    if (oldValue == null) {
      return false;
    } else {
      oldValue.active = false;
      return await db.update(AppTableNames.relay1TimesTbl, oldValue.toJson(),
          whereArgs: [id], where: 'id=?') >
          0;
    }
  }

  Future<bool> deleteRelay3TimeById(int id) async {
    Database db = await instance.database;
    Relay3TimeEntity? oldValue = await getRelays3TimeById(id);
    if (oldValue == null) {
      return false;
    } else {
      oldValue.active = false;
      return await db.update(AppTableNames.relay3TimesTbl, oldValue.toJson(),
          whereArgs: [id], where: 'id=?') >
          0;
    }
  }

  Future<int> updateRelay1TimeById(int id, String relayName, String uniqueID,
      String boardId, bool isOn, MyTime time1) async {
    //showCustomSnackBar('You Are Here');
    Database db = await instance.database;
    Relay1TimeEntity? oldRelay = await getRelays1TimeById(id);
    if (oldRelay != null) {
      oldRelay.name = relayName;
      oldRelay.uniqueId = int.parse(uniqueID);
      oldRelay.time1 = time1;
      oldRelay.boardId = int.parse(boardId);
      oldRelay.updatedAt = DateTime
          .now()
          .millisecondsSinceEpoch;
      oldRelay.isOn = isOn;
      Map<String, dynamic> relayModelEntity = oldRelay.toJson();
      int result = await db.update(
          AppTableNames.relay1TimesTbl, relayModelEntity,
          where: 'id=?', whereArgs: [id]);
      return result;
    } else {
      return 0;
    }
  }

  Future<int> updateRelay3TimeById(int id, String relayName, String uniqueID,
      String boardId, bool isOn, MyTime time1, MyTime time2,
      MyTime time3) async {
    //showCustomSnackBar('You Are Here');
    Database db = await instance.database;
    Relay3TimeEntity? oldRelay = await getRelays3TimeById(id);
    if (oldRelay != null) {
      oldRelay.name = relayName;
      oldRelay.uniqueId = int.parse(uniqueID);
      oldRelay.time1 = time1;
      oldRelay.time2 = time2;
      oldRelay.time3 = time3;
      oldRelay.boardId = int.parse(boardId);
      oldRelay.updatedAt = DateTime
          .now()
          .millisecondsSinceEpoch;
      oldRelay.isOn = isOn;
      Map<String, dynamic> relayModelEntity = oldRelay.toJson();
      int result = await db.update(
          AppTableNames.relay3TimesTbl, relayModelEntity,
          where: 'id=?', whereArgs: [id]);
      return result;
    } else {
      return 0;
    }
  }

  Future<List<Relay1TimeEntity>> getActive1TimeRelays() async {
    Database db = await instance.database;
    var relays = await db
        .query(AppTableNames.relay1TimesTbl, where: 'active=?', whereArgs: [1]);
    List<Relay1TimeEntity> relayList = relays.isNotEmpty
        ? relays.map((e) => Relay1TimeEntity.fromJson(e)).toList()
        : [];
    return relayList;
  }

  Future<List<Relay3TimeEntity>> getActive3TimeRelays() async {
    Database db = await instance.database;
    var relays = await db
        .query(AppTableNames.relay3TimesTbl, where: 'active=?', whereArgs: [1]);
    List<Relay3TimeEntity> relayList = relays.isNotEmpty
        ? relays.map((e) => Relay3TimeEntity.fromJson(e)).toList()
        : [];
    return relayList;

    ///Motion Detector
    //id         integer not null
    //         constraint motion_detector_pk
    //             primary key autoincrement,
    //     name varchar,
    //     is_on integer,
    //     unique_id integer,
    //     board_id   integer not null
    //         references boards
    //             on update cascade,
    //     created_at    integer,
    //     updated_at    integer,
    //     active        integer
    ///
  }

  Future<int> insertMotionDetector(String name, bool isOn, int uniqueId,
      int boardId) async {
    Map<String, dynamic> motionDetector = MotionDetectorEntity(
        deviceId: 0,
        updatedAt: DateTime
            .now()
            .millisecondsSinceEpoch,
        createdAt: DateTime
            .now()
            .millisecondsSinceEpoch,
        active: true,
        name: name,
        isOn: isOn,
        boardId: boardId,
        uniqueId: uniqueId)
        .toJson();
    Database db = await instance.database;
    return await db.insert(AppTableNames.motionDetectorTbl, motionDetector);
  }

  Future<MotionDetectorEntity?> getMotionDetectorById(int motionId) async {
    Database db = await instance.database;
    var _motion = await db.query(AppTableNames.motionDetectorTbl,
        where: 'id=?', whereArgs: [motionId]);
    List<MotionDetectorEntity> motionList = _motion.isNotEmpty
        ? _motion.map((e) => MotionDetectorEntity.fromJson(e)).toList()
        : [];
    return motionList == [] ? null : motionList[0];
  }

  Future<bool> deleteMotionDetectorById(int id) async {
    Database db = await instance.database;
    MotionDetectorEntity? oldValue = await getMotionDetectorById(id);
    if (oldValue == null) {
      return false;
    } else {
      oldValue.active = false;
      return await db.update(AppTableNames.motionDetectorTbl, oldValue.toJson(),
          whereArgs: [id], where: 'id=?') >
          0;
    }
  }

  Future<int> updateMotionDetectorById(int id, String name, String uniqueID,
      String boardId, bool isOn) async {
    //showCustomSnackBar('You Are Here');
    Database db = await instance.database;
    MotionDetectorEntity? oldRelay = await getMotionDetectorById(id);
    if (oldRelay != null) {
      oldRelay.name = name;
      oldRelay.uniqueId = int.parse(uniqueID);
      oldRelay.boardId = int.parse(boardId);
      oldRelay.updatedAt = DateTime
          .now()
          .millisecondsSinceEpoch;
      oldRelay.isOn = isOn;
      Map<String, dynamic> motionModelEntity = oldRelay.toJson();
      int result = await db.update(
          AppTableNames.motionDetectorTbl, motionModelEntity,
          where: 'id=?', whereArgs: [id]);
      return result;
    } else {
      return 0;
    }
  }

  Future<List<MotionDetectorEntity>> getActiveMotionDetector() async {
    Database db = await instance.database;
    var motions = await db.query(AppTableNames.motionDetectorTbl,
        where: 'active=?', whereArgs: [1]);
    List<MotionDetectorEntity> motionList = motions.isNotEmpty
        ? motions.map((e) => MotionDetectorEntity.fromJson(e)).toList()
        : [];
    return motionList;

    ///Motion Detector End
    ///Temp Detector
    //id         integer not null
    //         constraint temp_detector_pk
    //             primary key autoincrement,
    //     name varchar,
    //     is_on integer,
    //     unique_id integer,
    //     board_id   integer not null
    //         references boards
    //             on update cascade,
    //     temp integer,
    //     created_at    integer,
    //     updated_at    integer,
    //     active        integer
    ///
  }

  Future<int> insertTempDetector(String name, bool isOn, int uniqueId,
      int boardId, int temp, int sensorTypeId) async {
    Map<String, dynamic> tempDetector = SensorDetectionEntity(
        deviceId: 0,
        sensorTypeId: sensorTypeId,
        updatedAt: DateTime
            .now()
            .millisecondsSinceEpoch,
        createdAt: DateTime
            .now()
            .millisecondsSinceEpoch,
        active: true,
        name: name,
        isOn: isOn,
        boardId: boardId,
        uniqueId: uniqueId,
        value: temp)
        .toJson();
    Database db = await instance.database;
    return await db.insert(AppTableNames.tempDetectorTbl, tempDetector);
  }

  Future<SensorDetectionEntity?> getTempDetectorById(int tempId) async {
    Database db = await instance.database;
    var _temp = await db
        .query(
        AppTableNames.tempDetectorTbl, where: 'id=?', whereArgs: [tempId]);
    List<SensorDetectionEntity> tempList = _temp.isNotEmpty
        ? _temp.map((e) => SensorDetectionEntity.fromJson(e)).toList()
        : [];
    return tempList == [] ? null : tempList[0];
  }

  Future<bool> deleteTempDetectorById(int id) async {
    Database db = await instance.database;
    SensorDetectionEntity? oldValue = await getTempDetectorById(id);
    if (oldValue == null) {
      return false;
    } else {
      oldValue.active = false;
      return await db.update(AppTableNames.tempDetectorTbl, oldValue.toJson(),
          whereArgs: [id], where: 'id=?') >
          0;
    }
  }

  Future<int> updateTempDetectorById(int id, String name, String uniqueID,
      String boardId, bool isOn, int temp) async {
    //showCustomSnackBar('You Are Here');
    Database db = await instance.database;
    SensorDetectionEntity? oldTemp = await getTempDetectorById(id);
    if (oldTemp != null) {
      oldTemp.name = name;
      oldTemp.uniqueId = int.parse(uniqueID);
      oldTemp.boardId = int.parse(boardId);
      oldTemp.updatedAt = DateTime
          .now()
          .millisecondsSinceEpoch;
      oldTemp.isOn = isOn;
      oldTemp.value = temp;
      Map<String, dynamic> tempModelEntity = oldTemp.toJson();
      int result = await db.update(
          AppTableNames.tempDetectorTbl, tempModelEntity,
          where: 'id=?', whereArgs: [id]);
      return result;
    } else {
      return 0;
    }
  }

  Future<List<SensorDetectionEntity>> getActiveTempDetector() async {
    Database db = await instance.database;
    var temps = await db
        .query(
        AppTableNames.tempDetectorTbl, where: 'active=?', whereArgs: [1]);
    List<SensorDetectionEntity> tempList = temps.isNotEmpty
        ? temps.map((e) => SensorDetectionEntity.fromJson(e)).toList()
        : [];
    return tempList;

    ///Temp Detector End
    ///Temp Setter
    //id         integer not null
    //         constraint temp_setter_pk
    //             primary key autoincrement,
    //     name varchar,
    //     is_on integer,
    //     unique_id integer,
    //     board_id   integer not null
    //         references boards
    //             on update cascade,
    //     temp_low integer,
    //     temp_high integer,
    //     temp_tolerance integer,
    //     created_at    integer,
    //     updated_at    integer,
    //     active        integer
    ///
  }

  Future<int> insertTempSetter(int id,
      String name,
      bool isOn,
      int uniqueId,
      int sensorMin,
      int sensorMax,
      int sensorTolerance,
      int sensorTypeId,
      List<int>? sensorDetectorIds,
      String formula,
      int createdAt,
      int updatedAt,
      bool active) async {
    Map<String, dynamic> tempSetter = SensorSetterEntity(
        id: id,
        sensorDetectorIds: sensorDetectorIds,
        sensorMax: sensorMax,
        sensorMin: sensorMin,
        sensorTypeId: sensorTypeId,
        sensorTolerance: sensorTolerance,
        updatedAt: DateTime
            .now()
            .millisecondsSinceEpoch,
        createdAt: DateTime
            .now()
            .millisecondsSinceEpoch,
        active: true,
        name: name,
        isOn: isOn,
        uniqueId: uniqueId,
        formula: formula)
        .toJson();
    Database db = await instance.database;
    return await db.insert(AppTableNames.sensorSetterTbl, tempSetter);
  }

  Future<SensorSetterEntity?> getTempSetterById(int tempId) async {
    Database db = await instance.database;
    var _temp = await db
        .query(
        AppTableNames.sensorSetterTbl, where: 'id=?', whereArgs: [tempId]);
    List<SensorSetterEntity> tempList = _temp.isNotEmpty
        ? _temp.map((e) => SensorSetterEntity.fromJson(e)).toList()
        : [];
    return tempList == [] ? null : tempList[0];
  }

  Future<bool> deleteTempSetterById(int id) async {
    Database db = await instance.database;
    SensorSetterEntity? oldValue = await getTempSetterById(id);
    if (oldValue == null) {
      return false;
    } else {
      oldValue.active = false;
      return await db.update(AppTableNames.sensorSetterTbl, oldValue.toJson(),
          whereArgs: [id], where: 'id=?') >
          0;
    }
  }

  Future<int> updateTempSetterById(int id,
      String name,
      bool isOn,
      int uniqueId,
      int sensorMin,
      int sensorMax,
      int sensorTolerance,
      List<int>? sensorDetectorIds,
      String formula,
      int createdAt,
      int updatedAt,
      bool active) async {
    //showCustomSnackBar('You Are Here');
    Database db = await instance.database;
    SensorSetterEntity? oldTemp = await getTempSetterById(id);
    if (oldTemp != null) {
      oldTemp.formula = formula;
      oldTemp.sensorTolerance = sensorTolerance;
      oldTemp.sensorMin = sensorMin;
      oldTemp.sensorMax = sensorMax;
      oldTemp.sensorDetectorIds = sensorDetectorIds;
      oldTemp.active = active;
      oldTemp.name = name;
      oldTemp.updatedAt = DateTime
          .now()
          .millisecondsSinceEpoch;
      oldTemp.uniqueId = uniqueId;
      oldTemp.isOn = isOn;
      Map<String, dynamic> tempModelEntity = oldTemp.toJson();
      int result = await db.update(
          AppTableNames.sensorSetterTbl, tempModelEntity,
          where: 'id=?', whereArgs: [id]);
      return result;
    } else {
      return 0;
    }
  }

  Future<List<SensorSetterEntity>> getActiveTempSetter() async {
    Database db = await instance.database;
    var temps = await db
        .query(
        AppTableNames.sensorSetterTbl, where: 'active=?', whereArgs: [1]);
    List<SensorSetterEntity> tempList = temps.isNotEmpty
        ? temps.map((e) => SensorSetterEntity.fromJson(e)).toList()
        : [];
    return tempList;

    ///Temp Setter End
    ///Dimmer
    //id         integer not null
    //         constraint dimmer_pk
    //             primary key autoincrement,
    //     board_id   integer not null
    //         references ${AppTableNames.boardsTbl}
    //             on update cascade,
    //     device_id integer,
    //     unique_id integer,
    //     name     varchar,
    //     is_on     integer,
    //     value     integer,
    //     created_at    integer,
    //     updated_at    integer,
    //     active        integer
    ///
  }

  Future<int> insertDimmer(String name, bool isOn, int uniqueId, int boardId,
      int dimmerValue) async {
    Map<String, dynamic> dimmer = DimmerEntity(
        deviceId: 0,
        updatedAt: DateTime
            .now()
            .millisecondsSinceEpoch,
        createdAt: DateTime
            .now()
            .millisecondsSinceEpoch,
        active: true,
        name: name,
        isOn: isOn,
        boardId: boardId,
        uniqueId: uniqueId,
        value: dimmerValue)
        .toJson();
    Database db = await instance.database;
    return await db.insert(AppTableNames.dimmerTbl, dimmer);
  }

  Future<DimmerEntity?> getDimmerById(int dimmerId) async {
    Database db = await instance.database;
    var _dimmer = await db
        .query(AppTableNames.dimmerTbl, where: 'id=?', whereArgs: [dimmerId]);
    List<DimmerEntity> dimmerList = _dimmer.isNotEmpty
        ? _dimmer.map((e) => DimmerEntity.fromJson(e)).toList()
        : [];
    return dimmerList == [] ? null : dimmerList[0];
  }

  Future<bool> deleteDimmerById(int id) async {
    Database db = await instance.database;
    DimmerEntity? oldValue = await getDimmerById(id);
    if (oldValue == null) {
      return false;
    } else {
      oldValue.active = false;
      return await db.update(AppTableNames.dimmerTbl, oldValue.toJson(),
          whereArgs: [id], where: 'id=?') >
          0;
    }
  }

  Future<int> updateDimmerById(int id, String name, String uniqueID,
      String boardId, bool isOn, int dimmerValue) async {
    //showCustomSnackBar('You Are Here');
    Database db = await instance.database;
    DimmerEntity? oldDimmer = await getDimmerById(id);
    if (oldDimmer != null) {
      oldDimmer.name = name;
      oldDimmer.uniqueId = int.parse(uniqueID);
      oldDimmer.boardId = int.parse(boardId);
      oldDimmer.updatedAt = DateTime
          .now()
          .millisecondsSinceEpoch;
      oldDimmer.isOn = isOn;
      oldDimmer.value = dimmerValue;
      Map<String, dynamic> dimmerModelEntity = oldDimmer.toJson();
      int result = await db.update(AppTableNames.dimmerTbl, dimmerModelEntity,
          where: 'id=?', whereArgs: [id]);
      return result;
    } else {
      return 0;
    }
  }

  Future<List<DimmerEntity>> getActiveDimmer() async {
    Database db = await instance.database;
    var dimmers = await db
        .query(AppTableNames.dimmerTbl, where: 'active=?', whereArgs: [1]);
    List<DimmerEntity> dimmerList = dimmers.isNotEmpty
        ? dimmers.map((e) => DimmerEntity.fromJson(e)).toList()
        : [];
    return dimmerList;

    ///Dimmer End
  }

  Future<List<DeviceModelEntity>> getDevicesOfDeviceKindById(
      int deviceKindId) async {
    Database db = await instance.database;
    var devices = await db.query(AppTableNames.devicesTbl,
        where: 'device_kind_id=?', whereArgs: [deviceKindId]);
    return devices.isNotEmpty
        ? devices.map((e) => DeviceModelEntity.fromJson(e)).toList()
        : [];
  }

  Future<List<DeviceModelEntity>> getActiveDevicesOfBoard(int boardId) async {
    Database db = await instance.database;
    List<DeviceModelEntity> devices = [];
    List<int> deviceIds = [];
    List<DeviceKindEntity> deviceKinds =
    await DatabaseHelper.instance.getActiveDeviceKinds();
    BoardsModelEntity? boardsModelEntity =
    await DatabaseHelper.instance.getBoardById(boardId);
    if (boardsModelEntity != null) {
      for (var deviceKind in deviceKinds) {
        var _deviceIds = await db.query(deviceKind.deviceKindTblName!,
            where: 'board_id=? and active=?', whereArgs: [boardId, 1]);
        /*if (kDebugMode) {
          print('device_ids:' + _deviceIds.toString());
        }*/
        if (_deviceIds.isNotEmpty) {
          deviceIds.addAll(_deviceIds
              .map((e) => int.parse(e['device_id'].toString()))
              .toList());
        }
      }
    }
    if (deviceIds.isNotEmpty) {
      devices = await getDevicesFromIdList(deviceIds);
    }
    return devices;
  }

  Future<List<DeviceModelEntity>> getDevicesFromIdList(List<int> ids) async {
    List<int> _ids = [...ids, 1];
    Database db = await instance.database;
    var _devices = await db.query(AppTableNames.devicesTbl,
        whereArgs: _ids,
        where: 'id IN (${ids.map((_) => '?').join(', ')}) and active=?');
    List<DeviceModelEntity> deviceList = _devices.isNotEmpty
        ? _devices.map((e) => DeviceModelEntity.fromJson(e)).toList()
        : [];
    return deviceList;
  }

  Future<List<DeviceKindEntity>> getActiveDeviceKinds() async {
    Database db = await instance.database;
    var deviceKinds = await db
        .query(AppTableNames.deviceKindsTbl, where: 'active=?', whereArgs: [1]);
    List<DeviceKindEntity> deviceKindList = deviceKinds.isNotEmpty
        ? deviceKinds.map((e) => DeviceKindEntity.fromJson(e)).toList()
        : [];
    /*if (kDebugMode) {
      print('im here::' + deviceKindList.toString());
    }*/
    return deviceKindList;

    ///DEVICE KIND FUNCTIONS
  }

  Future<DeviceKindEntity?> getDeviceKindById(int deviceKindId) async {
    Database db = await instance.database;
    var _deviceKind = await db.query(AppTableNames.deviceKindsTbl,
        where: 'id=?', whereArgs: [deviceKindId]);
    List<DeviceKindEntity> deviceKindList = _deviceKind.isNotEmpty
        ? _deviceKind.map((e) => DeviceKindEntity.fromJson(e)).toList()
        : [];
    return deviceKindList == [] ? null : deviceKindList[0];
  }

  Future<bool> deleteDeviceKindById(int id) async {
    Database db = await instance.database;
    DeviceKindEntity? oldValue = await getDeviceKindById(id);
    ////debugPrint(oldValue!.toJson().toString());
    if (oldValue == null) {
      return false;
    } else {
      oldValue.active = false;
      return await db.update(AppTableNames.deviceKindsTbl, oldValue.toJson(),
          where: 'id=?', whereArgs: [id]) >
          0;
    }
  }

  Future<int> updateDeviceKindById(int id, String deviceKindName,
      String deviceKindIcon, String deviceKindTblName) async {
    //showCustomSnackBar('You Are Here');
    Database db = await instance.database;
    DeviceKindEntity? oldDK = await getDeviceKindById(id);
    if (oldDK != null) {
      oldDK.deviceKind = deviceKindName;
      oldDK.deviceKindIcon = deviceKindIcon;
      oldDK.deviceKindTblName = deviceKindTblName;
      oldDK.updatedAt = DateTime
          .now()
          .millisecondsSinceEpoch;
      Map<String, dynamic> deviceKindModel = oldDK.toJson();
      int result = await db.update(
          AppTableNames.deviceKindsTbl, deviceKindModel,
          where: 'id=?', whereArgs: [id]);
      return result;
    } else {
      return 0;
    }
  }

  Future<List<DeviceModelEntity>> getActiveDevicesOfDeviceKindById(
      int deviceKindId) async {
    Database db = await instance.database;
    var devices = await db.query(AppTableNames.devicesTbl,
        where: 'device_kind_id=? and active=?', whereArgs: [deviceKindId, 1]);
    return devices.isNotEmpty
        ? devices.map((e) => DeviceModelEntity.fromJson(e)).toList()
        : [];

    ///DEVICE KIND FUNCTIONS END
    ///Device FUNCTIONS
  }

  Future<DeviceModelEntity?> getDeviceById(int deviceId) async {
    Database db = await instance.database;
    var _devices = await db
        .query(AppTableNames.devicesTbl, where: 'id=?', whereArgs: [deviceId]);
    List<DeviceModelEntity> deviceList = _devices.isNotEmpty
        ? _devices.map((e) => DeviceModelEntity.fromJson(e)).toList()
        : [];
    return deviceList == [] ? null : deviceList[0];
  }

  Future<bool> deleteDeviceById(int id) async {
    Database db = await instance.database;
    DeviceModelEntity? oldValue = await getDeviceById(id);
    ////debugPrint(oldValue!.toJson().toString());
    if (oldValue == null) {
      return false;
    } else {
      await updateDeviceIdNode(
          0, oldValue.deviceKindId, oldValue.deviceKindIdId!);
      oldValue.active = false;
      return await db.update(AppTableNames.devicesTbl, oldValue.toJson(),
          where: 'id=?', whereArgs: [id]) >
          0;
    }
  }

  Future<int> updateDeviceById(int id, String deviceName, int roomId,
      String lastState, int deviceKindId, int deviceKindIdId) async {
    //showCustomSnackBar('You Are Here');
    Database db = await instance.database;
    DeviceModelEntity? oldDevice = await getDeviceById(id);
    if (oldDevice != null) {
      if (oldDevice.deviceKindId != deviceKindId ||
          oldDevice.deviceKindIdId != deviceKindIdId) {
        await updateDeviceIdNode(id, deviceKindId, deviceKindIdId);
        await updateDeviceIdNode(
            0, oldDevice.deviceKindId, oldDevice.deviceKindIdId!);
      }
      oldDevice.deviceKindIdId = deviceKindIdId;
      oldDevice.deviceKindId = deviceKindId;
      oldDevice.deviceName = deviceName;
      oldDevice.roomId = roomId;
      oldDevice.lastState = lastState;
      oldDevice.updatedAt = DateTime
          .now()
          .millisecondsSinceEpoch;
      Map<String, dynamic> deviceModel = oldDevice.toJson();
      int result = await db.update(AppTableNames.devicesTbl, deviceModel,
          where: 'id=?', whereArgs: [id]);
      return result;
    } else {
      return 0;
    }

    ///Device FUNCTIONS
    ///Settings Functions
  }

  Future<List<SettingEntity>> getSettingsAll({required int boardId}) async {
    Database db = await instance.database;
    var settings1 = await db.query(AppTableNames.settingsTbl,
        whereArgs: [boardId], where: 'board_id=?');
    List<SettingEntity> settingsList = settings1.isNotEmpty
        ? settings1.map((e) => SettingEntity.fromJson(e)).toList()
        : [];
    return settingsList;

    ///Settings Functions End
  }

  Future<List<BoardTypeEntity>> getActiveBoardTypes() async {
    Database db = await instance.database;
    var _boardTypes = await db.query(AppTableNames.boardTypeTbl,
        whereArgs: [1], where: 'active=?');
    List<BoardTypeEntity> list = _boardTypes.isNotEmpty
        ? _boardTypes.map((e) => BoardTypeEntity.fromJson(e)).toList()
        : [];
    return list;
  }

  Future<BoardWithFullDetails> getBoardWithFullDetail(int boardId) async {
    BoardWithFullDetails boardWithFullDetails =
    BoardWithFullDetails(mainBoard: await getBoardById(boardId));
    boardWithFullDetails.tempDetects = await getActiveSensorDetectorOfBoard(
        tblName: AppTableNames.tempDetectorTbl, boardId: boardId);
    boardWithFullDetails.soilSensors = await getActiveSensorDetectorOfBoard(
        tblName: AppTableNames.soilDetectionTbl, boardId: boardId);
    boardWithFullDetails.humidSensors = await getActiveSensorDetectorOfBoard(
        tblName: AppTableNames.humidityDetectionTbl, boardId: boardId);
    boardWithFullDetails.gasSensors = await getActiveSensorDetectorOfBoard(
        tblName: AppTableNames.gasDetectionTbl, boardId: boardId);
    boardWithFullDetails.motionDetectors =
    await getActiveMotionDetectorOfBoard(boardId);
    boardWithFullDetails.dimmers = await getActiveDimmerOfBoard(boardId);
    boardWithFullDetails.relay3Times =
    await getActiveRelay3TimeOfBoard(boardId);
    boardWithFullDetails.relay1Times =
    await getActiveRelay1TimeOfBoard(boardId);
    return boardWithFullDetails;
  }

  Future<bool> deleteBoardDetComponents(int boardId) async {
    bool result = true;
    result = result &&
        await deleteActiveSensorDetectorsOfBoard(
            boardId: boardId, tblName: AppTableNames.tempDetectorTbl) &&
        await deleteActiveSensorDetectorsOfBoard(
            boardId: boardId, tblName: AppTableNames.soilDetectionTbl) &&
        await deleteActiveSensorDetectorsOfBoard(
            boardId: boardId, tblName: AppTableNames.humidityDetectionTbl) &&
        await deleteActiveSensorDetectorsOfBoard(
            boardId: boardId, tblName: AppTableNames.gasDetectionTbl) &&
        await deleteActiveMotionDetectorOfBoard(boardId) &&
        await deleteActiveDimmersOfBoard(boardId) &&
        await deleteActiveRelay3TimeOfBoard(boardId) &&
        await deleteActiveRelay1TimeOfBoard(boardId);
    return result;
  }

  Future<bool> deleteActiveSensorDetectorsOfBoard(
      {required String tblName, required int boardId}) async {
    bool result = true;
    Database db = await instance.database;
    List<SensorDetectionEntity>? list =
    await getActiveSensorDetectorOfBoard(boardId: boardId, tblName: tblName);
    if (list == null) {
      return true;
    }
    for (SensorDetectionEntity temp in list) {
      temp.active = false;
      temp.updatedAt = DateTime
          .now()
          .millisecondsSinceEpoch;
      result = result &&
          await db.update(AppTableNames.tempDetectorTbl, temp.toJson(),
              where: 'id=?', whereArgs: [temp.id]) >
              0;
    }
    return result;
  }

  Future<bool> deleteActiveDimmersOfBoard(int boardId) async {
    bool result = true;
    Database db = await instance.database;
    List<DimmerEntity>? list = await getActiveDimmerOfBoard(boardId);
    if (list == null) {
      return true;
    }
    for (DimmerEntity temp in list) {
      temp.active = false;
      temp.updatedAt = DateTime
          .now()
          .millisecondsSinceEpoch;
      result = result &&
          await db.update(AppTableNames.dimmerTbl, temp.toJson(),
              where: 'id=?', whereArgs: [temp.id]) >
              0;
    }
    return result;
  }

  Future<bool> deleteActiveMotionDetectorOfBoard(int boardId) async {
    bool result = true;
    Database db = await instance.database;
    List<MotionDetectorEntity>? list =
    await getActiveMotionDetectorOfBoard(boardId);
    if (list == null) {
      return true;
    }
    for (MotionDetectorEntity temp in list) {
      temp.active = false;
      temp.updatedAt = DateTime
          .now()
          .millisecondsSinceEpoch;
      result = result &&
          await db.update(AppTableNames.motionDetectorTbl, temp.toJson(),
              where: 'id=?', whereArgs: [temp.id]) >
              0;
    }
    return result;
  }

  Future<bool> deleteActiveRelay3TimeOfBoard(int boardId) async {
    bool result = true;
    Database db = await instance.database;
    List<Relay3TimeEntity>? list = await getActiveRelay3TimeOfBoard(boardId);
    if (list == null) {
      return true;
    }
    for (Relay3TimeEntity temp in list) {
      temp.active = false;
      temp.updatedAt = DateTime
          .now()
          .millisecondsSinceEpoch;
      result = result &&
          await db.update(AppTableNames.relay3TimesTbl, temp.toJson(),
              where: 'id=?', whereArgs: [temp.id]) >
              0;
    }
    return result;
  }

  Future<bool> deleteActiveRelay1TimeOfBoard(int boardId) async {
    bool result = true;
    Database db = await instance.database;
    List<Relay1TimeEntity>? list = await getActiveRelay1TimeOfBoard(boardId);
    if (list == null) {
      return true;
    }
    for (Relay1TimeEntity temp in list) {
      temp.active = false;
      temp.updatedAt = DateTime
          .now()
          .millisecondsSinceEpoch;
      result = result &&
          await db.update(AppTableNames.relay1TimesTbl, temp.toJson(),
              where: 'id=?', whereArgs: [temp.id]) >
              0;
    }
    return result;
  }

  Future<List<SensorDetectionEntity>?> getActiveSensorDetectorOfBoard(
      {required String tblName, required int boardId}) async {
    Database db = await instance.database;
    var _sensorDetectors = await db.query(tblName,
        where: 'active=? and board_id=?', whereArgs: [1, boardId]);
    List<SensorDetectionEntity>? sensorDetectorList = _sensorDetectors
        .isNotEmpty
        ? _sensorDetectors.map((e) => SensorDetectionEntity.fromJson(e))
        .toList()
        : null;
    return sensorDetectorList;
  }

  Future<List<DimmerEntity>?> getActiveDimmerOfBoard(int boardId) async {
    Database db = await instance.database;
    var _tempQuery = await db.query(AppTableNames.dimmerTbl,
        where: 'active=? and board_id=?', whereArgs: [1, boardId]);
    List<DimmerEntity>? list = _tempQuery.isNotEmpty
        ? _tempQuery.map((e) => DimmerEntity.fromJson(e)).toList()
        : null;
    return list;
  }

  Future<List<MotionDetectorEntity>?> getActiveMotionDetectorOfBoard(
      int boardId) async {
    Database db = await instance.database;
    var _tempQuery = await db.query(AppTableNames.motionDetectorTbl,
        where: 'active=? and board_id=?', whereArgs: [1, boardId]);
    List<MotionDetectorEntity>? list = _tempQuery.isNotEmpty
        ? _tempQuery.map((e) => MotionDetectorEntity.fromJson(e)).toList()
        : null;
    return list;
  }

  Future<List<Relay3TimeEntity>?> getActiveRelay3TimeOfBoard(
      int boardId) async {
    Database db = await instance.database;
    var _tempQuery = await db.query(AppTableNames.relay3TimesTbl,
        where: 'active=? and board_id=?', whereArgs: [1, boardId]);
    List<Relay3TimeEntity>? list = _tempQuery.isNotEmpty
        ? _tempQuery.map((e) => Relay3TimeEntity.fromJson(e)).toList()
        : null;
    return list;
  }

  Future<List<Relay1TimeEntity>?> getActiveRelay1TimeOfBoard(
      int boardId) async {
    Database db = await instance.database;
    var _tempQuery = await db.query(AppTableNames.relay1TimesTbl,
        where: 'active=? and board_id=?', whereArgs: [1, boardId]);
    List<Relay1TimeEntity>? list = _tempQuery.isNotEmpty
        ? _tempQuery.map((e) => Relay1TimeEntity.fromJson(e)).toList()
        : null;
    return list;
  }

  Future<List<BoardsModelEntity>> getActiveBoardsByBoardType(
      int boardTypeId) async {
    Database db = await instance.database;
    var _boards = await db.query(AppTableNames.boardsTbl,
        where: 'active=? and board_type=?', whereArgs: [1, boardTypeId]);
    return _boards.isNotEmpty
        ? _boards.map((e) => BoardsModelEntity.fromJson(e)).toList()
        : [];
  }

  Future<List<DeviceKindsUnique>> getDeviceKindsAllInstance(int deviceKindId,
      {int deviceId = 0}) async {
    Database db = await instance.database;
    DeviceKindEntity? kindEntity = await getDeviceKindById(deviceKindId);
    var devKindsAll = await db.query(kindEntity!.deviceKindTblName!,
        whereArgs: [1, 0, deviceId],
        where: 'active=? and (device_id=? or device_id=?)');
    return devKindsAll.isNotEmpty
        ? devKindsAll.map((e) => DeviceKindsUnique.fromJson(e)).toList()
        : [];
  }

  Future<List<String>> getActiveTableNames() async {
    List<DeviceKindEntity> deviceKinds = await getActiveDeviceKinds();
    List<String> activeTables = [];
    for (var deviceKind in deviceKinds) {
      activeTables.add(deviceKind.deviceKindTblName!);
    }
    return activeTables;
  }

  Future<int> getSensorTypeId(String sensorTbl) async {
    Database db = await instance.database;
    var sensor = await db.query(AppTableNames.sensorTypeTbl,
        whereArgs: [sensorTbl, 1], where: 'sensor_tbl_name=? and active=?');
    SensorTypeModel? sensorTypeModel = sensor.isEmpty
        ? null
        : sensor
        .map((e) => SensorTypeModel.fromJson(e))
        .toList()
        .first;
    if (sensorTypeModel == null) {
      return 0;
    } else {
      return sensorTypeModel.id!;
    }
  }
}
