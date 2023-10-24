import 'dart:convert';

/// id : 1
/// setting_name : "name"
/// value : true
/// unique_id : 1
/// created_at : 1
/// updated_at : 1
/// active : true
SettingEntity settingEntityFromJson(String str) =>
    SettingEntity.fromJson(json.decode(str));

String settingEntityToJson(SettingEntity data) => json.encode(data.toJson());

class SettingEntity {
  SettingEntity({
    this.id,
    this.boardId,
    this.settingName,
    this.value,
    this.uniqueId,
    this.createdAt,
    this.updatedAt,
    this.active,
  });

  SettingEntity.fromJson(dynamic json) {
    id = json['id'];
    settingName = json['setting_name'];
    value = json['value'] != 0;
    boardId = json['board_id'];
    uniqueId = json['unique_id'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    active = json['active'] != 0;
  }

  int? id;
  String? settingName;
  bool? value;
  int? uniqueId;
  int? boardId;
  int? createdAt;
  int? updatedAt;
  bool? active;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = id;
    map['setting_name'] = settingName;
    map['value'] = value! ? 1 : 0;
    map['unique_id'] = uniqueId;
    map['board_id'] = boardId;
    map['created_at'] = createdAt;
    map['updated_at'] = updatedAt;
    map['active'] = active! ? 1 : 0;
    return map;
  }

  @override
  bool operator ==(Object other) {
    // TODO: implement ==
    return (other is SettingEntity) &&
        (other.id == id) &&
        (other.settingName == settingName) &&
        (other.value == value) &&
        (other.uniqueId == uniqueId) &&
        (other.boardId == boardId) &&
        (other.createdAt == createdAt) &&
        (other.updatedAt == updatedAt) &&
        (other.active == active);
  }
}
