import 'package:turkeysh_smart_home/data/model/db_models/boards_model_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/device_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/sensor_setter_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/sensor_type_entity.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/sensor_detection_with_device.dart';

class SensorSetterWithDevices {
  late SensorTypeModel sensorTypeModel;
  late SensorSetterEntity sensorSetterEntity;
  late BoardsModelEntity boardsModelEntity;
  BoardsModelEntity? gsmControllerBoard;
  BoardsModelEntity? wifiControllerBoard;
  late List<DeviceModelEntity> devicesMin;
  late List<DeviceModelEntity> devicesMax;
  late List<SensorDetectionWithDevice> sensors;

  SensorSetterWithDevices(
      {required this.sensorSetterEntity,
      required this.devicesMax,
      required this.boardsModelEntity,
      required this.sensorTypeModel,
      required this.devicesMin,
      required this.sensors,
      this.gsmControllerBoard,
      this.wifiControllerBoard});
}
