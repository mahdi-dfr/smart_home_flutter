import 'package:turkeysh_smart_home/data/model/db_models/boards_model_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/device_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/relay_3_time_entity.dart';

class Relay3TimeWithDevice {
  late Relay3TimeEntity relay3timeEntity;
  BoardsModelEntity? gsmController;
  BoardsModelEntity? wifiController;
  DeviceModelEntity? device;
  late bool modeNormal;

  Relay3TimeWithDevice(
      {required this.relay3timeEntity,
      required this.modeNormal,
      this.device,
      this.gsmController,
      this.wifiController});
}
