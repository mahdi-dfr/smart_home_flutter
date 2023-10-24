import 'package:turkeysh_smart_home/data/model/db_models/boards_model_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/device_entity.dart';
import '../db_models/relay_1_time_entity.dart';

class Relay1TimeWithDevice {
  late Relay1TimeEntity relay1TimeEntity;
  BoardsModelEntity? gsmControllerBoard;
  BoardsModelEntity? wifiControllerBoard;
  late bool timeEnabled;
  late bool normalMode;
  DeviceModelEntity? device;

  Relay1TimeWithDevice(
      {required this.relay1TimeEntity,
      required this.timeEnabled,
      this.device,
      this.gsmControllerBoard,
      this.wifiControllerBoard,
      required this.normalMode});
}
