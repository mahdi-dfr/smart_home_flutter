import 'package:turkeysh_smart_home/data/model/db_models/dimmer_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/motion_detector_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/relay_1_time_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/relay_3_time_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/sensor_detection_entity.dart';

class DeviceKindsUnique {
  int? id;
  int? boardId;
  String? name;
  int? uniqueId;
  bool? active;
  int? deviceId;
  int? createdAt;
  int? updatedAt;

  DeviceKindsUnique(
      {this.id,
      this.boardId,
      this.name,
      this.uniqueId,
      this.deviceId,
      this.updatedAt,
      this.createdAt,
      this.active});

  DeviceKindsUnique.fromRelay3Time(Relay3TimeEntity entity) {
    id = entity.id;
    uniqueId = entity.uniqueId;
    boardId = entity.boardId;
    name = entity.name;
    deviceId = entity.deviceId;
    active = entity.active;
    createdAt = entity.createdAt;
    updatedAt = entity.updatedAt;
  }

  DeviceKindsUnique.fromRelay1Time(Relay1TimeEntity entity) {
    id = entity.id;
    boardId = entity.boardId;
    uniqueId = entity.uniqueId;
    name = entity.name;
    deviceId = entity.deviceId;
    active = entity.active;
    createdAt = entity.createdAt;
    updatedAt = entity.updatedAt;
  }

  DeviceKindsUnique.fromMotionDetector(MotionDetectorEntity entity) {
    id = entity.id;
    name = entity.name;
    boardId = entity.boardId;
    uniqueId = entity.uniqueId;
    deviceId = entity.deviceId;
    active = entity.active;
    createdAt = entity.createdAt;
    updatedAt = entity.updatedAt;
  }

  DeviceKindsUnique.fromTempDetector(SensorDetectionEntity entity) {
    id = entity.id;
    uniqueId = entity.uniqueId;
    name = entity.name;
    boardId = entity.boardId;
    deviceId = entity.deviceId;
    active = entity.active;
    createdAt = entity.createdAt;
    updatedAt = entity.updatedAt;
  }

  DeviceKindsUnique.fromDimmer(DimmerEntity entity) {
    id = entity.id;
    name = entity.name;
    uniqueId = entity.uniqueId;
    boardId = entity.boardId;
    deviceId = entity.deviceId;
    active = entity.active;
    createdAt = entity.createdAt;
    updatedAt = entity.updatedAt;
  }

  DeviceKindsUnique.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    uniqueId = json['unique_id'];
    boardId = json['board_id'];
    deviceId = json['device_id'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    active = json['active'] != 0;
  }

  Map<String, dynamic> toJson() {
    Map<String, dynamic> data = {};
    data['id'] = id;
    data['name'] = name;
    data['unique_id'] = uniqueId;
    data['board_id'] = boardId;
    data['device_id'] = deviceId;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['active'] = active! ? 1 : 0;
    return data;
  }
}
