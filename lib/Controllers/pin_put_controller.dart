import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:turkeysh_smart_home/Helpers/sms_helper_repo.dart';
import 'package:turkeysh_smart_home/Utils/common_functions.dart';
import 'package:turkeysh_smart_home/data/model/body/phone_number.dart';
import 'package:turkeysh_smart_home/data/model/db_models/sms_entity.dart';

class PinPutController extends GetxController {
  late String pinCode;

  //String? appSignature;
  late TextEditingController pinTC;

  @override
  void onInit() {
    super.onInit();
    pinTC = TextEditingController();
    pinCode = (int.parse(Get.arguments['pin_code']) + 100000).toString();
  }

  /*getAppSignature() {
    SmsAutoFill().getAppSignature.then((value) {
      debugPrint('appSign:' + value);
      appSignature = value;
    });
  }*/
  Future<bool> resendSMS() async {
    SmsEntity? smsEntity = await SMSHelperRepo.instance
        .getSMSEntity(id: (int.parse(pinCode) - 100000));
    if (smsEntity != null) {
      return await CommonFunctions.sendSMSToBoard(
          smsEntity.smsContent!,
          MyPhoneNumber.fromJson(jsonDecode(smsEntity.phoneNumber!))
              .completeNumber);
    }
    return false;
  }

  @override
  void dispose() {
    pinTC.dispose();
    super.dispose();
  }
}
