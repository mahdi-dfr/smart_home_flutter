import 'dart:convert';

/// id : 1
/// name : "varchar"
/// sensor_tbl_name:'tableName'
/// min : 0
/// max : 99
/// unit : "celsius"
/// created_at : 23
/// updated_at : 25
/// active : true
SensorTypeModel sensorTypeModelFromJson(String str) =>
    SensorTypeModel.fromJson(json.decode(str));

String sensorTypeModelToJson(SensorTypeModel data) =>
    json.encode(data.toJson());

class SensorTypeModel {
  SensorTypeModel({
    int? id,
    String? name,
    String? sensorTblName,
    int? min,
    int? max,
    String? unit,
    int? createdAt,
    int? updatedAt,
    bool? active,
  }) {
    _id = id;
    _name = name;
    _sensorTblName = sensorTblName;
    _min = min;
    _max = max;
    _unit = unit;
    _createdAt = createdAt;
    _updatedAt = updatedAt;
    _active = active;
  }

  SensorTypeModel.fromJson(dynamic json) {
    _id = json['id'];
    _name = json['name'];
    _sensorTblName = json['sensor_tbl_name'];
    _min = json['min'];
    _max = json['max'];
    _unit = json['unit'];
    _createdAt = json['created_at'];
    _updatedAt = json['updated_at'];
    _active = json['active'] != 0;
  }

  int? _id;
  String? _name;
  String? _sensorTblName;
  int? _min;
  int? _max;
  String? _unit;
  int? _createdAt;
  int? _updatedAt;
  bool? _active;

  int? get id => _id;

  String? get name => _name;

  String? get sensorTblName => _sensorTblName;

  int? get min => _min;

  int? get max => _max;

  String? get unit => _unit;

  int? get createdAt => _createdAt;

  int? get updatedAt => _updatedAt;

  bool? get active => _active;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = _id;
    map['name'] = _name;
    map['sensor_tbl_name'] = _sensorTblName;
    map['min'] = _min;
    map['max'] = _max;
    map['unit'] = _unit;
    map['created_at'] = _createdAt;
    map['updated_at'] = _updatedAt;
    if (_active != null) {
      if (_active!) {
        map['active'] = 1;
      } else {
        map['active'] = 0;
      }
    } else {
      map['active'] = 0;
    }
    return map;
  }
}
