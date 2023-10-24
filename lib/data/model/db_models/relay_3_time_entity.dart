import 'dart:convert';
import 'package:b/b.dart' as b;
import 'package:turkeysh_smart_home/data/model/widget_models/my_time.dart';

class Relay3TimeEntity {
  int? id;
  String name = 'New Relay';
  bool? isOn;
  int? uniqueId;
  int boardId = 1;
  int deviceId = 0;
  MyTime? time1;
  MyTime? time2;
  MyTime? time3;
  int? createdAt;
  int? updatedAt;
  bool? active;

  Relay3TimeEntity(
      {required this.name,
      this.uniqueId,
      required this.boardId,
      required this.deviceId,
      this.id,
      this.isOn,
      this.time1,
      this.time2,
      this.time3,
      this.active,
      this.createdAt,
      this.updatedAt});

  Relay3TimeEntity.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    isOn = json['is_on'] != 0;
    if (json['time1'] != null) {
      time1 = MyTime.fromJson(jsonDecode(json['time1']));
    } else {
      time1 = MyTime(days: []);
    }
    if (json['time2'] != null) {
      time2 = MyTime.fromJson(jsonDecode(json['time2']));
    } else {
      time2 = MyTime(days: []);
    }
    if (json['time3'] != null) {
      time3 = MyTime.fromJson(jsonDecode(json['time3']));
    } else {
      time3 = MyTime(days: []);
    }
    uniqueId = json['unique_id'];
    boardId = json['board_id'];
    deviceId = json['device_id'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    active = json['active'] != 0;
  }

  Relay3TimeEntity.formSMSString({required String smsStringChar}) {
    smsStringChar = convertRelay3TimeString(input: smsStringChar);
    isOn = smsStringChar.substring(2, 3) != '0';
    if (smsStringChar.substring(3, 4) != '0') {
      time1 = MyTime.fromSMSString(smsStringChar.substring(4, 21));
    } else {
      time1 = MyTime(days: []);
    }
    if (smsStringChar.substring(21, 22) != '0') {
      time2 = MyTime.fromSMSString(smsStringChar.substring(22, 39));
    } else {
      time2 = MyTime(days: []);
    }
    if (smsStringChar.substring(39, 40) != '0') {
      time3 = MyTime.fromSMSString(smsStringChar.substring(40));
    } else {
      time3 = MyTime(days: []);
    }
  }

  String convertRelay3TimeString({required String input}) {
    String output = '';
    output =
        b.BaseConversion(from: b.base16, to: b.base2)(input.substring(0, 1))
            .padLeft(3, '0');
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
                input.substring(8, 11)))
            .padLeft(4, '0');
    output = output +
        (b.BaseConversion(from: b.hexadecimal, to: b.binary)(
                input.substring(11, 13)))
            .padLeft(8, '0');
    output = output + input.substring(13, 14);
    output = output +
        (b.BaseConversion(from: b.hexadecimal, to: b.decimal)(
                input.substring(14, 17)))
            .padLeft(4, '0');
    output = output + input.substring(17, 18);
    output = output +
        (b.BaseConversion(from: b.hexadecimal, to: b.decimal)(
                input.substring(18, 21)))
            .padLeft(4, '0');
    output = output +
        (b.BaseConversion(from: b.hexadecimal, to: b.binary)(
                input.substring(21, 23)))
            .padLeft(8, '0');
    output = output + input.substring(23, 24);
    output = output +
        (b.BaseConversion(from: b.hexadecimal, to: b.decimal)(
                input.substring(24, 27)))
            .padLeft(4, '0');
    output = output + input.substring(27, 28);
    output = output +
        (b.BaseConversion(from: b.hexadecimal, to: b.decimal)(
                input.substring(28)))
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
    if (time2 != null) {
      data['time2'] = jsonEncode(time2!.toJson());
    }
    if (time3 != null) {
      data['time3'] = jsonEncode(time3!.toJson());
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
    return (other is Relay3TimeEntity) &&
        (other.name == name) &&
        (other.uniqueId == uniqueId) &&
        (other.boardId == boardId) &&
        (other.deviceId == deviceId) &&
        (other.id == id) &&
        (other.isOn == isOn) &&
        (other.time1 == time1) &&
        (other.time2 == time2) &&
        (other.time3 == time3) &&
        (other.active == active) &&
        (other.createdAt == createdAt) &&
        (other.updatedAt == updatedAt);
  }
}
