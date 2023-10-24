import 'dart:convert';

/// id : 1
/// unique_id : 1
/// board_id : 1
/// phone_number : "var"
/// name : "varchar"
/// call : true
/// sms : true
/// created_at : 1
/// updated_at : 1
/// active : true
SmsContactEntity smsContactEntityFromJson(String str) =>
    SmsContactEntity.fromJson(json.decode(str));

String smsContactEntityToJson(SmsContactEntity data) =>
    json.encode(data.toJson());

class SmsContactEntity {
  SmsContactEntity({
    this.id,
    this.uniqueId,
    this.boardId,
    this.phoneNumber,
    this.name,
    this.call,
    this.sms,
    this.createdAt,
    this.updatedAt,
    this.active,
  });

  SmsContactEntity.fromJson(dynamic json) {
    id = json['id'];
    uniqueId = json['unique_id'];
    boardId = json['board_id'];
    phoneNumber = json['phone_number'];
    name = json['name'];
    call = json['call'] != 0;
    sms = json['sms'] != 0;
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    active = json['active'] != 0;
  }

  int? id;
  int? uniqueId;
  int? boardId;
  String? phoneNumber;
  String? name;
  bool? call;
  bool? sms;
  int? createdAt;
  int? updatedAt;
  bool? active;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = id;
    map['unique_id'] = uniqueId;
    map['board_id'] = boardId;
    map['phone_number'] = phoneNumber;
    map['name'] = name;
    map['call'] = call! ? 1 : 0;
    map['sms'] = sms! ? 1 : 0;
    map['created_at'] = createdAt;
    map['updated_at'] = updatedAt;
    map['active'] = active! ? 1 : 0;
    return map;
  }
}
