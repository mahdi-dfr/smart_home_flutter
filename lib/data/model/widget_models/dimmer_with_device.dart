import 'package:turkeysh_smart_home/data/model/db_models/boards_model_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/device_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/dimmer_entity.dart';

class DimmerWithDevice {
  late DimmerEntity dimmerEntity;
  BoardsModelEntity? gsmControllerBoard;
  BoardsModelEntity? wifiControllerBoard;
  DeviceModelEntity? device;

  DimmerWithDevice(
      {required this.dimmerEntity,
      this.device,
      this.gsmControllerBoard,
      this.wifiControllerBoard});
}
