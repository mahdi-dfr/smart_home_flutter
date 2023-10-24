import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:turkeysh_smart_home/Helpers/setting_helper_repo.dart';
import 'package:turkeysh_smart_home/data/model/db_models/boards_model_entity.dart';

class GSMLoginInputController extends GetxController {
  List<BoardsModelEntity> gsmBoards = [];
  bool edited = false;
  late TextEditingController phoneNumberTC;
  late TextEditingController passwordTC;
  late TextEditingController smsBoardIdTC;

  @override
  void onInit() {
    phoneNumberTC = TextEditingController();
    passwordTC = TextEditingController();
    smsBoardIdTC = TextEditingController();
    getData();
    super.onInit();
  }

  getData() {
    SettingHelperRepo.instance.getGSMBoards().then((value) {
      gsmBoards = value!;
      update();
    });
  }
}
