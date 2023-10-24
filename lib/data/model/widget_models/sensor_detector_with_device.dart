import 'package:turkeysh_smart_home/data/model/db_models/boards_model_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/device_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/sensor_detection_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/sensor_type_entity.dart';

class SensorDetectorWithDevice {
  late SensorDetectionEntity sensorDetectionEntity;
  late SensorTypeModel sensorTypeModel;
  BoardsModelEntity? gsmControllerBoard;
  BoardsModelEntity? wifiControllerBoard;
  DeviceModelEntity? device;

  SensorDetectorWithDevice(
      {required this.sensorDetectionEntity,
      required this.sensorTypeModel,
      this.wifiControllerBoard,
      this.gsmControllerBoard,
      this.device});
}
