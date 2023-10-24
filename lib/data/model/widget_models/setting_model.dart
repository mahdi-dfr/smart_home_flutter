import 'package:flutter/material.dart';

class SettingModel {
  String settingTitle;
  String sharedKey;
  IconData settingIcon;
  bool settingValue;
  ValueChanged<bool?> onChangeOnOff;

  SettingModel(
      {required this.settingTitle,
      required this.sharedKey,
      required this.onChangeOnOff,
      required this.settingIcon,
      required this.settingValue});
}
