import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:turkeysh_smart_home/Helpers/database_helper.dart';
import 'package:turkeysh_smart_home/data/model/db_models/setting_entity.dart';

class GSMSettingController extends GetxController {
  late int boardId;
  List<SettingEntity> settingList = [];
  List<SettingEntity> settingListOriginal = [];
  List<int> changes = [];
  TimeOfDay boardTime = TimeOfDay.now();
  int boardDay = 0;
  final List<IconData> settingIcons = [
    Icons.sms,
    Icons.call,
    Icons.electrical_services,
    Icons.settings_remote,
    Icons.mode,
    Icons.language,
    Icons.settings_remote_outlined,
    Icons.wifi_lock
  ];

  Future<List<SettingEntity>> getSettings() async {
    return await DatabaseHelper.instance.getSettingsAll(boardId: boardId);
  }

  init() {
    boardTime = TimeOfDay.now();
    getSettings().then((value) {
      settingList = value;
      update();
    });
  }

  @override
  void onInit() {
    boardId = int.parse(Get.arguments['board_id']);
    getSettings().then((value) {
      settingListOriginal = value;
    });
    super.onInit();
  }

  List<int> createChangeList(
      {required List<SettingEntity> data,
      required List<SettingEntity> originalData}) {
    changes = [];
    for (int i = 0; i < originalData.length; i++) {
      if (!(data[i] == originalData[i])) {
        changes.add(i);
      }
    }
    return changes;
  }
}
