import 'dart:convert';

/// id : 1
/// board_id : 1
/// number : "varchar"
/// password : "varchar"
/// created_at : 1
/// updated_at : 1
/// active : true
SmsLoginEntity smsLoginEntityFromJson(String str) =>
    SmsLoginEntity.fromJson(json.decode(str));

String smsLoginEntityToJson(SmsLoginEntity data) => json.encode(data.toJson());

class SmsLoginEntity {
  SmsLoginEntity({
    this.id,
    this.boardId,
    this.number,
    this.password,
    this.createdAt,
    this.updatedAt,
    this.active,
  });

  SmsLoginEntity.fromJson(dynamic json) {
    id = json['id'];
    boardId = json['board_id'];
    number = json['number'];
    password = json['password'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    active = json['active'] != 0;
  }

  int? id;
  int? boardId;
  String? number;
  String? password;
  int? createdAt;
  int? updatedAt;
  bool? active;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = id;
    map['board_id'] = boardId;
    map['number'] = number;
    map['password'] = password;
    map['created_at'] = createdAt;
    map['updated_at'] = updatedAt;
    map['active'] = active! ? 1 : 0;
    return map;
  }
}
