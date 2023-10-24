import 'package:turkeysh_smart_home/data/model/db_models/device_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/sensor_detection_entity.dart';

class SensorDetectionWithDevice {
  SensorDetectionEntity sensorDetectionEntity;
  DeviceModelEntity? deviceModelEntity;

  SensorDetectionWithDevice(
      {required this.sensorDetectionEntity, this.deviceModelEntity});
}
