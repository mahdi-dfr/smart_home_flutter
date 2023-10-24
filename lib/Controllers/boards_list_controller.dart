import 'dart:convert';
import 'package:expandable/expandable.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:intl_phone_field/countries.dart';
import 'package:intl_phone_field/phone_number.dart';
import 'package:turkeysh_smart_home/Helpers/database_helper.dart';
import 'package:turkeysh_smart_home/Helpers/setting_helper_repo.dart';
import 'package:turkeysh_smart_home/Utils/app_constants.dart';
import 'package:turkeysh_smart_home/Views/Screens/boards/board_list/sms_contact_bottom_sheet.dart';
import 'package:turkeysh_smart_home/data/model/body/phone_number.dart';
import 'package:turkeysh_smart_home/data/model/db_models/board_with_board_type.dart';
import 'package:turkeysh_smart_home/data/model/db_models/device_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/sms_contact_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/sms_login_entity.dart';

class BoardsListController extends GetxController {
  List<bool> contactStates = [];
  List<BoardWithBoardType> boardsList = [];
  List<int> gsmIds = [];
  List<int> wifiIds = [];
  late SmsLoginEntity smsLoginEntity;
  late List<SmsContactEntity> smsContacts;
  late ExpandableController expandableController;

// SMSLogin Bottom sheet
  late MyPhoneNumber phoneNumber;
  late FocusNode setPhoneNumberFN;
  late TextEditingController passwordTC;
  late FocusNode passwordFN;
  late TextEditingController newPasswordTC;
  late FocusNode newPasswordFN;

  // Contact Bottom sheet
  late List<TextEditingController> contactNameTCList;
  late List<TextEditingController> contactPNumberTCList;
  late List<MyPhoneNumber> contactPhoneNumbers;
  late List<ValueChanged<PhoneNumber>?> onChangePhoneNumber;
  late List<ValueChanged<Country>?> onChangeCountry;

  @override
  void onInit() {
    expandableController = ExpandableController();
    passwordTC = TextEditingController();
    newPasswordTC = TextEditingController();
    setPhoneNumberFN = FocusNode();
    passwordFN = FocusNode();
    newPasswordFN = FocusNode();
    getActiveBoards();
    super.onInit();
  }

  void getActiveBoards() {
    boardsList = [];
    DatabaseHelper.instance.getActiveBoardsWithBoardType().then((value) async {
      if (value.isNotEmpty) {
        boardsList = value;
        gsmIds = await SettingHelperRepo.instance
                .getGSMBoardTypeId(AppConstants.gsmBoardsName) ??
            [];
        wifiIds = await SettingHelperRepo.instance
                .getWifiBoardTypeId(AppConstants.wifiBoardsName) ??
            [];
        update();
      }
    });
  }

  Future<bool> deleteBoardById(int id) async {
    bool result = await DatabaseHelper.instance.deleteBoardsById(id);
    getActiveBoards();
    update();
    return result;
  }

  Future<List<DeviceModelEntity>> getActiveDevicesOfBoard(int boardId) async {
    return await DatabaseHelper.instance.getActiveDevicesOfBoard(boardId);
  }

  Future<SmsLoginEntity?> getActiveSMSLogin(int boardId) async {
    return await SettingHelperRepo.instance.getActiveSMSLogin(boardId);
  }

  Future<List<SmsContactEntity>?> getActiveSMSContact(int boardId) async {
    return await SettingHelperRepo.instance.getActiveSMSContacts(boardId);
  }

  Future<void> updateContactBottomSheet(int boardId) async {
    smsContacts = (await getActiveSMSContact(boardId))!;
    contactNameTCList = [];
    contactPNumberTCList = [];
    contactPhoneNumbers = [];
    onChangePhoneNumber = [];
    onChangeCountry = [];
    for (int i = 0; i < smsContacts.length; i++) {
      contactStates.add(false);
      contactNameTCList.add(TextEditingController(text: smsContacts[i].name));
      contactPhoneNumbers
          .add(MyPhoneNumber.fromJson(jsonDecode(smsContacts[i].phoneNumber!)));
      contactPNumberTCList
          .add(TextEditingController(text: contactPhoneNumbers[i].number));
      onChangePhoneNumber.add((value) {
        contactPhoneNumbers[i] = MyPhoneNumber.fromPhoneNumber(value);
        //contactPNumberTCList[i].text = value.number;
        update();
      });
      onChangeCountry.add((value) {
        contactPhoneNumbers[i].countryISOCode = value.code;
        contactPhoneNumbers[i].countryCode = value.dialCode;
        update();
      });
    }
    update();
  }

  void openContactBottomSheet(int boardId) async {
    await updateContactBottomSheet(boardId);
    Get.bottomSheet(SMSContactBottomSheet(
      myController: Get.find<BoardsListController>(),
      boardId: boardId,
    ));
  }

  @override
  void dispose() {
    setPhoneNumberFN.dispose();
    expandableController.dispose();
    passwordFN.dispose();
    newPasswordFN.dispose();
    passwordTC.dispose();
    newPasswordTC.dispose();
    contactNameTCList.map((e) => e.dispose());
    contactPNumberTCList.map((e) => e.dispose());
    super.dispose();
  }
}
