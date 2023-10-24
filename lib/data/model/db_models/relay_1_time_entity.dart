import 'dart:convert';
import 'package:b/b.dart' as b;
import 'package:flutter/material.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/my_time.dart';

class Relay1TimeEntity {
  int? id;
  String name = 'New Relay';
  bool? isOn;
  int? uniqueId;
  int boardId = 1;
  int deviceId = 0;
  MyTime? time1;
  int? createdAt;
  int? updatedAt;
  bool? active;

  Relay1TimeEntity(
      {required this.name,
      this.uniqueId,
      required this.boardId,
      required this.deviceId,
      this.id,
      this.isOn,
      this.time1,
      this.active,
      this.createdAt,
      this.updatedAt});

  Relay1TimeEntity.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    isOn = json['is_on'] != 0;
    if (json['time1'] != null) {
      time1 = MyTime.fromJson(jsonDecode(json['time1']));
    } else {
      time1 = MyTime(days: []);
    }
    uniqueId = json['unique_id'];
    boardId = json['board_id'];
    deviceId = json['device_id'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    active = json['active'] != 0;
  }

  Relay1TimeEntity.formSMSString({required String smsStringChar}) {
    debugPrint('string16Base:$smsStringChar');
    smsStringChar = convertRelay1TimeString(input: smsStringChar);
    debugPrint('string2Base:$smsStringChar');
    isOn = smsStringChar.substring(2, 3) != '0';
    if (smsStringChar.substring(3, 4) != '0') {
      time1 = MyTime.fromSMSString(smsStringChar.substring(4));
    } else {
      time1 = MyTime(days: []);
    }
  }

  String convertRelay1TimeString({required String input}) {
    String output = '';
    output = b.BaseConversion(from: b.hexadecimal, to: b.base2)(
            input.substring(0, 1))
        .padLeft(3, '0');
    //debugPrint('output' + output);
    output = output +
        (b.BaseConversion(from: b.hexadecimal, to: b.binary)(
                input.substring(1, 3)))
            .padLeft(8, '0');
    output = output + input.substring(3, 4);
    output = output +
        (b.BaseConversion(from: b.hexadecimal, to: b.decimal)(
                input.substring(4, 7)))
            .padLeft(4, '0');
    output = output + input.substring(7, 8);
    output = output +
        (b.BaseConversion(from: b.hexadecimal, to: b.decimal)(
                input.substring(8)))
            .padLeft(4, '0');
    return output;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['name'] = name;
    data['is_on'] = isOn! ? 1 : 0;
    if (time1 != null) {
      data['time1'] = jsonEncode(time1!.toJson());
    }
    data['unique_id'] = uniqueId;
    data['board_id'] = boardId;
    data['device_id'] = deviceId;
    data['id'] = id;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['active'] = active! ? 1 : 0;
    return data;
  }

  @override
  bool operator ==(Object other) {
    // TODO: implement ==
    return (other is Relay1TimeEntity) &&
        (other.name == name) &&
        (other.uniqueId == uniqueId) &&
        (other.boardId == boardId) &&
        (other.deviceId == deviceId) &&
        (other.id == id) &&
        (other.isOn == isOn) &&
        (other.time1 == time1) &&
        (other.active == active) &&
        (other.createdAt == createdAt) &&
        (other.updatedAt == updatedAt);
  }
}
