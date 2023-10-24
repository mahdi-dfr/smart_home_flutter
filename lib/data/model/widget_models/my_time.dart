import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:turkeysh_smart_home/Utils/app_constants.dart';

class MyTime {
  List<int> days = [];
  TimeOfDay? timeOff;
  TimeOfDay? timeOn;

  MyTime.fromJson(Map<String, dynamic> json) {
    days = json['days'].cast<int>();
    timeOff =
        json['time_off'] != '' ? convertStringTime(json['time_off']) : null;
    timeOn = json['time_on'] != '' ? convertStringTime(json['time_on']) : null;
  }

  MyTime.fromSMSString(String myTime) {
    for (int i = 0; i < 7; i++) {
      if (myTime.substring(i, i + 1) == '1') {
        days.add(i);
      }
    }

    String timeOnCheck = myTime.substring(7, 8);

    if (timeOnCheck == '0') {
      /////
      timeOn = null;
    } else {
      timeOn = getTimeOf4String(myTime.substring(8, 12));
    }
    String timeOffCheck = myTime.substring(12, 13);

    if (timeOffCheck == '0') {
      timeOff = null;
    } else {
      timeOff = getTimeOf4String(myTime.substring(13));
    }
  }

  TimeOfDay getTimeOf4String(String time) {
    return TimeOfDay(
        hour: time.substring(0, 2).toInt(), minute: time.substring(2).toInt());
  }

  Map<String, dynamic> toJson() {
    Map<String, dynamic> data = <String, dynamic>{};
    data['days'] = days;
    data['time_on'] = timeOn != null ? formatTimeOfDay(timeOn!) : '';
    data['time_off'] = timeOff != null ? formatTimeOfDay(timeOff!) : '';
    return data;
  }

  MyTime({required this.days, this.timeOff, this.timeOn});

  static String formatTimeOfDay(TimeOfDay tod) {
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, tod.hour, tod.minute);
    final format = DateFormat.Hm(); //"17:00"
    return format.format(dt);
  }

  TimeOfDay convertStringTime(String time) {
    return TimeOfDay(
        hour: int.parse(time.split(":")[0]),
        minute: int.parse(time.split(":")[1]));
  }

  static String formatTime4Digit(TimeOfDay? time) {
    if (time == null) {
      return '0000';
    } else {
      return (time.hour < 10
              ? '0' + time.hour.toString()
              : time.hour.toString()) +
          (time.minute < 10
              ? '0' + time.minute.toString()
              : time.minute.toString());
    }
  }

  String convertTimeForSMS() {
    String str = '';
    for (int i = 0; i < 7; i++) {
      str += days.contains(i) ? '1' : '0';
    }
    str += timeOn == null ? '0' : '1';
    str += formatTime4Digit(timeOn);
    str += timeOff == null ? '0' : '1';
    str += formatTime4Digit(timeOff);
    return str;
  }

  String convertMyTimeToString() {
    String tmp = '';
    for (int i = 0; i < AppConstants.wwekDays.length; i++) {
      if (days.contains(i)) {
        tmp = tmp + (tmp == '' ? ' ' : ', ') + AppConstants.wwekDays[i].tr;
      }
    }
    if (timeOn != null) {
      tmp = tmp + ' ' + 'time_on'.tr + ':' + ' ' + formatTimeOfDay(timeOn!);
    }
    if (timeOff != null) {
      tmp = tmp + ' ' + 'time_off'.tr + ':' + ' ' + formatTimeOfDay(timeOff!);
    }
    return tmp;
  }
}
