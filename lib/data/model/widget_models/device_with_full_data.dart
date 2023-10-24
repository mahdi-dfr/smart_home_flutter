import 'package:turkeysh_smart_home/data/model/db_models/device_kind_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/device_entity.dart';

class DeviceWithFullData {
  late DeviceModelEntity deviceModelEntity;
  DeviceKindEntity? deviceKindEntity;

  DeviceWithFullData({required this.deviceModelEntity, this.deviceKindEntity});
}
