import 'dart:convert';

/// id : 1
/// name : "varchar"
/// sensor_type_id : 1
/// is_on : true
/// unique_id : 1
/// board_id : 1
/// device_id : 1
/// gas_percent : 1
/// unit : "varchar"
/// created_at : 1
/// updated_at : 1
/// active : true
SensorDetectionEntity sensorDetectionEntityFromJson(String str) =>
    SensorDetectionEntity.fromJson(json.decode(str));

String sensorDetectionEntityToJson(SensorDetectionEntity data) =>
    json.encode(data.toJson());

class SensorDetectionEntity {
  SensorDetectionEntity({
    this.id,
    this.name,
    this.sensorTypeId,
    this.isOn,
    this.uniqueId,
    this.boardId,
    this.deviceId,
    this.value,
    this.unit,
    this.createdAt,
    this.updatedAt,
    this.active,
  });

  SensorDetectionEntity.fromJson(dynamic json) {
    id = json['id'];
    name = json['name'];
    sensorTypeId = json['sensor_type_id'];
    isOn = json['is_on'] != 0;
    uniqueId = json['unique_id'];
    boardId = json['board_id'];
    deviceId = json['device_id'];
    value = json['value'];
    unit = json['unit'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    active = json['active'] != 0;
  }

  int? id;
  String? name;
  int? sensorTypeId;
  bool? isOn;
  int? uniqueId;
  int? boardId;
  int? deviceId;
  int? value;
  String? unit;
  int? createdAt;
  int? updatedAt;
  bool? active;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = id;
    map['name'] = name;
    map['sensor_type_id'] = sensorTypeId;
    map['is_on'] = isOn! ? 1 : 0;
    map['unique_id'] = uniqueId;
    map['board_id'] = boardId;
    map['device_id'] = deviceId;
    map['value'] = value;
    map['unit'] = unit;
    map['created_at'] = createdAt;
    map['updated_at'] = updatedAt;
    map['active'] = active! ? 1 : 0;
    return map;
  }

  @override
  bool operator ==(Object other) {
    // TODO: implement ==
    return (other is SensorDetectionEntity) &&
        (other.id == id) &&
        (other.name == name) &&
        (other.sensorTypeId == sensorTypeId) &&
        (other.isOn == isOn) &&
        (other.uniqueId == uniqueId) &&
        (other.boardId == boardId) &&
        (other.deviceId == deviceId) &&
        (other.value == value) &&
        (other.unit == unit) &&
        (other.createdAt == createdAt) &&
        (other.updatedAt == updatedAt) &&
        (other.active == active);
  }
}
