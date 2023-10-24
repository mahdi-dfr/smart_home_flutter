import 'package:turkeysh_smart_home/data/model/db_models/boards_model_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/device_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/motion_detector_entity.dart';

class MotionDetectorWithDevice {
  late MotionDetectorEntity motionDetectorEntity;
  BoardsModelEntity? gsmControllerBoard;
  BoardsModelEntity? wifiControllerBoard;
  late bool modeNormal;
  DeviceModelEntity? device;

  MotionDetectorWithDevice(
      {required this.modeNormal,
      required this.motionDetectorEntity,
      this.gsmControllerBoard,
      this.wifiControllerBoard,
      this.device});
}
