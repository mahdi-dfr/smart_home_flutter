import 'dart:convert';

/// id : 1
/// board_id : 1
/// device_id : 1
/// unique_id : 1
/// name : "dimmer"
/// is_on : true
/// value : 1
/// created_at : 1
/// updated_at : 1
/// active : true
DimmerEntity dimmerEntityFromJson(String str) =>
    DimmerEntity.fromJson(json.decode(str));

String dimmerEntityToJson(DimmerEntity data) => json.encode(data.toJson());

class DimmerEntity {
  DimmerEntity({
    this.id,
    this.boardId,
    this.deviceId,
    this.uniqueId,
    this.name,
    this.isOn,
    this.value,
    this.createdAt,
    this.updatedAt,
    this.active,
  });

  DimmerEntity.fromJson(dynamic json) {
    id = json['id'];
    boardId = json['board_id'];
    deviceId = json['device_id'];
    uniqueId = json['unique_id'];
    name = json['name'];
    isOn = json['is_on'] != 0;
    value = json['value'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    active = json['active'] != 0;
  }

  int? id;
  int? boardId;
  int? deviceId;
  int? uniqueId;
  String? name;
  bool? isOn;
  int? value;
  int? createdAt;
  int? updatedAt;
  bool? active;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = id;
    map['board_id'] = boardId;
    map['device_id'] = deviceId;
    map['unique_id'] = uniqueId;
    map['name'] = name;
    map['is_on'] = isOn! ? 1 : 0;
    map['value'] = value;
    map['created_at'] = createdAt;
    map['updated_at'] = updatedAt;
    map['active'] = active! ? 1 : 0;
    return map;
  }

  @override
  bool operator ==(Object other) {
    // TODO: implement ==
    return (other is DimmerEntity) &&
        (other.name == name) &&
        (other.value == value) &&
        (other.isOn == isOn) &&
        (other.id == id) &&
        (other.active == active) &&
        (other.deviceId == deviceId);
  }
}
