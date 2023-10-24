import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:turkeysh_smart_home/Helpers/room_helper_repo.dart';
import 'package:turkeysh_smart_home/Helpers/sensor_setter_helper_repo.dart';
import 'package:turkeysh_smart_home/Utils/app_constants.dart';
import 'package:turkeysh_smart_home/Utils/app_tables_names.dart';
import 'package:turkeysh_smart_home/Views/base/custom_snackbar.dart';
import 'package:turkeysh_smart_home/data/model/db_models/boards_model_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/sensor_setter_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/sensor_type_entity.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/device_with_full_data.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/sensor_detection_with_device.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/sensor_setter_with_device.dart';

class ConditionSetterInputController extends GetxController {
  List<SensorSetterWithDevices> setterList = [];
  late TextEditingController conditionNameTC;
  late FocusNode conditionNameFN;
  late FocusNode inputBoardFN;
  late FocusNode inputSensorType;
  int boardId = 0;
  int sensorTypeId = 0;
  List<int> sensorsSelected = [];
  List<int> deviceMaxSelected = [];
  List<int> deviceMinSelected = [];
  String aggregateFunc = AppConstants.aggregateFunctions[0];
  List<BoardsModelEntity> boards = [];
  List<SensorDetectionWithDevice> sensorsListDevice = [];
  List<SensorTypeModel> sensorTypeList = [];
  List<DeviceWithFullData> devicesMax = [];
  List<DeviceWithFullData> devicesMin = [];

  @override
  void onInit() {
    conditionNameTC = TextEditingController();
    conditionNameFN = FocusNode();
    inputBoardFN = FocusNode();
    inputSensorType = FocusNode();
    getInitialData();
    super.onInit();
  }

  @override
  dispose() {
    conditionNameFN.dispose();
    conditionNameTC.dispose();
    inputBoardFN.dispose();
    inputSensorType.dispose();
    super.dispose();
  }

  getInitialData() {
    SensorSetterHelperRepo.instance.getInputBoards().then((value) {
      boards = value ?? [];
      update();
    });
    SensorSetterHelperRepo.instance.getActiveSensorTypeModels().then((value) {
      sensorTypeList = value;
      update();
    });
  }

  getSensorListOfInputBoard(String sensorTblName) {
    SensorSetterHelperRepo.instance
        .getActiveSensorsOfInputBoard(boardId, sensorTypeId)
        .then((value) {
      sensorsListDevice = value ?? [];
      update();
    });
  }

  getInputDevicesOfInputBoard() {
    SensorSetterHelperRepo.instance.getOutputDevices(boardId).then((value) {
      devicesMax = value;
      devicesMin = value;
      update();
    });
  }

  bool checkInputs() {
    if (conditionNameTC.text.isEmpty) {
      showCustomSnackBar('condition_name_is_required'.tr, isError: true);
      conditionNameFN.requestFocus();
      return false;
    }
    if (boardId == 0) {
      showCustomSnackBar('input_board_is_required'.tr, isError: true);
      inputBoardFN.requestFocus();
      return false;
    }
    if (sensorTypeId == 0) {
      showCustomSnackBar('sensor_type_is_required'.tr, isError: true);
      inputSensorType.requestFocus();
      return false;
    }
    if (sensorsSelected.isEmpty) {
      showCustomSnackBar('sensors_not_selected'.tr, isError: true);
      return false;
    } else if (deviceMaxSelected.isEmpty && deviceMinSelected.isEmpty) {
      showCustomSnackBar('no_device_is_selected'.tr, isError: true);
      return false;
    }
    return true;
  }

  Future<bool> insertConditionSetter() async {
    SensorTypeModel sensorTypeModel =
        await RoomHelperRepo.instance.getActiveSensorModelById(sensorTypeId);
    int min = 10;
    int max = 89;
    if (sensorTypeModel.sensorTblName == AppTableNames.soilDetectionTbl) {
      min = 0;
      max = 1;
    }
    return await SensorSetterHelperRepo.instance
        .insertSensorSetter(SensorSetterEntity(
      name: conditionNameTC.text,
      formula: aggregateFunc,
      isOn: false,
      active: true,
      inputBoardId: boardId,
      sensorDetectorIds: sensorsSelected,
      sensorMaxSiren: max,
      sensorMax: max,
      sensorMin: min,
      sensorMinSiren: min,
      sensorMaxDevices: deviceMaxSelected,
      sensorMinDevices: deviceMinSelected,
      sensorTolerance: 1,
      sensorTypeId: sensorTypeId,
    ));
  }
}
