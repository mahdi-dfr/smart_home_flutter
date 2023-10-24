import 'package:get/get.dart';
import 'package:turkeysh_smart_home/Helpers/scenario_helper_repo.dart';
import 'package:turkeysh_smart_home/data/model/db_models/scenario_model_entity.dart';

class ScenarioListController extends GetxController {
  List<ScenarioModelEntity> scenarioList = [];

  @override
  void onInit() {
    getScenarios();
    super.onInit();
  }

  void getScenarios() {
    ScenarioHelperRepo.instance.getActiveScenarios().then((value) {
      scenarioList = value;
      update();
    });
  }
}
