import 'package:turkeysh_smart_home/data/model/db_models/boards_model_entity.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/device_kinds_unique.dart';

class DeviceKindsUniqueWithBoard {
  DeviceKindsUnique? deviceKindsUnique;
  BoardsModelEntity? boardsModelEntity;

  DeviceKindsUniqueWithBoard({this.deviceKindsUnique, this.boardsModelEntity});
}
