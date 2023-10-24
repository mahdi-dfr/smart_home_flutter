import 'dart:convert';

/// id : 1
/// name : "varchar"
/// is_on : true
/// unique_id : 1
/// sensor_type_id : 1
/// sensor_min : 1
/// sensor_max : 1
/// sensor_tolerance : 1
/// sensor_detector_ids : [1,2,3,5]
/// formula : "varchar"
/// created_at : 1
/// updated_at : 1
/// active : true
SensorSetterEntity tempSetterEntityFromJson(String str) =>
    SensorSetterEntity.fromJson(json.decode(str));

String tempSetterEntityToJson(SensorSetterEntity data) =>
    json.encode(data.toJson());

class SensorSetterEntity {
  SensorSetterEntity({
    this.id,
    this.name,
    this.isOn,
    this.uniqueId,
    this.sensorTypeId,
    this.sensorMin,
    this.sensorMinSiren,
    this.inputBoardId,
    this.sensorMax,
    this.sensorMaxSiren,
    this.sensorTolerance,
    this.sensorDetectorIds,
    this.sensorMaxDevices,
    this.sensorMinDevices,
    this.formula,
    this.createdAt,
    this.updatedAt,
    this.active,
  });

  SensorSetterEntity.fromJson(dynamic json) {
    id = json['id'];
    name = json['name'];
    isOn = json['is_on'] != 0;
    uniqueId = json['unique_id'];
    inputBoardId = json['input_board_id'];
    sensorTypeId = json['sensor_type_id'];
    sensorMin = json['sensor_min'];
    sensorMinSiren = json['sensor_min_siren'];
    sensorMaxSiren = json['sensor_max_siren'];
    sensorMax = json['sensor_max'];
    sensorTolerance = json['sensor_tolerance'];
    sensorDetectorIds = json['sensor_detector_ids'] != null
        ? jsonDecode(json['sensor_detector_ids']).cast<int>()
        : [];
    sensorMaxDevices = json['sensor_max_devices'] != null
        ? jsonDecode(json['sensor_max_devices']).cast<int>()
        : [];
    sensorMinDevices = json['sensor_min_devices'] != null
        ? jsonDecode(json['sensor_min_devices']).cast<int>()
        : [];
    formula = json['formula'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    active = json['active'] != 0;
  }

  int? id;
  String? name;
  bool? isOn;
  int? uniqueId;
  int? inputBoardId;
  int? sensorTypeId;
  int? sensorMin;
  int? sensorMinSiren;
  int? sensorMax;
  int? sensorMaxSiren;
  int? sensorTolerance;
  List<int>? sensorDetectorIds;
  List<int>? sensorMinDevices;
  List<int>? sensorMaxDevices;
  String? formula;
  int? createdAt;
  int? updatedAt;
  bool? active;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = id;
    map['name'] = name;
    map['is_on'] = isOn! ? 1 : 0;
    map['unique_id'] = uniqueId;
    map['input_board_id'] = inputBoardId;
    map['sensor_type_id'] = sensorTypeId;
    map['sensor_min'] = sensorMin;
    map['sensor_min_siren'] = sensorMinSiren;
    map['sensor_max'] = sensorMax;
    map['sensor_max_siren'] = sensorMaxSiren;
    map['sensor_tolerance'] = sensorTolerance;
    map['sensor_detector_ids'] = jsonEncode(sensorDetectorIds);
    map['sensor_min_devices'] = jsonEncode(sensorMinDevices);
    map['sensor_max_devices'] = jsonEncode(sensorMaxDevices);
    map['formula'] = formula;
    map['created_at'] = createdAt;
    map['updated_at'] = updatedAt;
    map['active'] = active! ? 1 : 0;
    return map;
  }

  @override
  bool operator ==(Object other) {
    // TODO: implement ==
    return (other is SensorSetterEntity) &&
        (other.id == id) &&
        (other.name == name) &&
        (other.isOn == isOn) &&
        (other.inputBoardId == inputBoardId) &&
        (other.uniqueId == uniqueId) &&
        (other.sensorTypeId == sensorTypeId) &&
        (other.sensorMin == sensorMin) &&
        (other.sensorMinSiren == sensorMinSiren) &&
        (other.sensorMax == sensorMax) &&
        (other.sensorMaxSiren == sensorMaxSiren) &&
        (other.sensorTolerance == sensorTolerance) &&
        (other.sensorDetectorIds == sensorDetectorIds) &&
        (other.formula == formula) &&
        (other.createdAt == createdAt) &&
        (other.updatedAt == updatedAt) &&
        (other.active == active);
  }
}
