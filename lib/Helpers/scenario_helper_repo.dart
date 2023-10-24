import 'package:sqflite/sqflite.dart';
import 'package:turkeysh_smart_home/Helpers/database_helper.dart';
import 'package:turkeysh_smart_home/Utils/app_tables_names.dart';
import 'package:turkeysh_smart_home/data/model/db_models/scenario_device_model_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/scenario_model_entity.dart';

class ScenarioHelperRepo {
  ScenarioHelperRepo._privateConstructor();

  static final ScenarioHelperRepo instance =
      ScenarioHelperRepo._privateConstructor();

  Future<List<ScenarioModelEntity>> getActiveScenarios() async {
    Database db = await DatabaseHelper.instance.database;
    var scenarios = await db
        .query(AppTableNames.scenariosTbl, where: 'active=?', whereArgs: [1]);
    return scenarios.isNotEmpty
        ? scenarios.map((e) => ScenarioModelEntity.fromJson(e)).toList()
        : [];
  }

  Future<int> insertScenario(String scenarioName) async {
    Database db = await DatabaseHelper.instance.database;
    Map<String, dynamic> scenario = ScenarioModelEntity(
      scenarioName: scenarioName,
      active: true,
      createdAt: DateTime.now().millisecondsSinceEpoch,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    ).toJson();
    return db.insert(AppTableNames.scenariosTbl, scenario);
  }

  Future<bool> insertScenarioDevice(
      {required int deviceId,
      required int scenarioId,
      required String status}) async {
    Map<String, dynamic> scenarioDevice = ScenarioDeviceModelEntity(
            updatedAt: DateTime.now().millisecondsSinceEpoch,
            active: true,
            createdAt: DateTime.now().millisecondsSinceEpoch,
            deviceId: deviceId,
            scenarioId: scenarioId,
            status: status)
        .toJson();
    Database db = await DatabaseHelper.instance.database;
    return (await db.insert(
            AppTableNames.scenariosDetailsTbl, scenarioDevice)) >
        0;
  }
}
