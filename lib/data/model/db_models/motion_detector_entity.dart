import 'dart:convert';

/// id : 1
/// name : "name"
/// is_on : true
/// unique_id : 1
/// board_id : 1
/// device_id : 1
/// created_at : 1
/// updated_at : 1
/// active : true
MotionDetectorEntity motionDetectorEntityFromJson(String str) =>
    MotionDetectorEntity.fromJson(json.decode(str));

String motionDetectorEntityToJson(MotionDetectorEntity data) =>
    json.encode(data.toJson());

class MotionDetectorEntity {
  MotionDetectorEntity({
    this.id,
    this.name,
    this.isOn,
    this.uniqueId,
    this.boardId,
    this.deviceId,
    this.createdAt,
    this.updatedAt,
    this.active,
  });

  MotionDetectorEntity.fromJson(dynamic json) {
    id = json['id'];
    name = json['name'];
    isOn = json['is_on'] != 0;
    uniqueId = json['unique_id'];
    boardId = json['board_id'];
    deviceId = json['device_id'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    active = json['active'] != 0;
  }

  int? id;
  String? name;
  bool? isOn;
  int? uniqueId;
  int? boardId;
  int? deviceId;
  int? createdAt;
  int? updatedAt;
  bool? active;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = id;
    map['name'] = name;
    map['is_on'] = isOn! ? 1 : 0;
    map['unique_id'] = uniqueId;
    map['board_id'] = boardId;
    map['device_id'] = deviceId;
    map['created_at'] = createdAt;
    map['updated_at'] = updatedAt;
    map['active'] = active! ? 1 : 0;
    return map;
  }

  @override
  bool operator ==(Object other) {
    // TODO: implement ==
    return (other is MotionDetectorEntity) &&
        (other.id == id) &&
        (other.name == name) &&
        (other.isOn == isOn) &&
        (other.uniqueId == uniqueId) &&
        (other.boardId == boardId) &&
        (other.deviceId == deviceId) &&
        (other.createdAt == createdAt) &&
        (other.updatedAt == updatedAt) &&
        (other.active == active);
  }
}
