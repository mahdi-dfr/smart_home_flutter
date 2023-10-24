import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:telephony/telephony.dart';
import 'package:turkeysh_smart_home/Helpers/sms_helper_repo.dart';
import 'package:turkeysh_smart_home/Utils/common_functions.dart';
import 'package:turkeysh_smart_home/Views/base/custom_snackbar.dart';
import 'package:turkeysh_smart_home/data/model/body/phone_number.dart';
import 'package:turkeysh_smart_home/data/model/db_models/sms_entity.dart';
import 'package:turkeysh_smart_home/main.dart';

class WaitSMSController extends GetxController {
  late String pinCode;
  bool smsContentManually = false;
  late SmsEntity? smsEntity;
  String smsContent = '';
  late Telephony telephony;
  bool canExit = false;
  late FocusNode smsContentFN;
  late TextEditingController smsContentTC;

  @override
  void onInit() {
    telephony = Telephony.instance;
    smsContentTC = TextEditingController();
    smsContentFN = FocusNode();
    pinCode = (int.parse(Get.arguments['pin_code'])).toString();
    getSMSEntity();
    super.onInit();
  }

  getSMSEntity() async {
    SMSHelperRepo.instance.getSMSEntity(id: (int.parse(pinCode))).then((value) {
      smsEntity = value;
      update();
    });
  }

  Future<bool> resendSMS() async {
    if (smsEntity != null) {
      return await CommonFunctions.sendSMSToBoard(
          smsEntity!.smsContent!,
          MyPhoneNumber.fromJson(jsonDecode(smsEntity!.phoneNumber!))
              .completeNumber);
    }
    return false;
  }

  Future<void> initPlatformState() async {
    // Platform messages may fail, so we use a try/catch PlatformException.
    // If the widget was removed from the tree while the asynchronous platform
    // message was in flight, we want to discard the reply rather than calling
    // setState to update our non-existent appearance.
    final bool? result = await telephony.requestPhoneAndSmsPermissions;
    if (result != null && result) {
      telephony.listenIncomingSms(
          onNewMessage: onMessage,
          onBackgroundMessage: backgroundMessageHandler);
    }
  }

  onMessage(SmsMessage message) {
    /*debugPrint('sms_received');
    debugPrint('sms_address' + message.address.toString());
    debugPrint('sms_received' + message.toString());
    debugPrint('sms_received' + smsEntity!.phoneNumber!.substring(1));*/
    // Handle message
    if (message.address!.contains(
        MyPhoneNumber.fromJson(jsonDecode(smsEntity!.phoneNumber!))
            .completeNumber
            .substring(3))) {
      smsContent = message.body ?? '';
      update();
    }
  }

  @override
  void onReady() {
    super.onReady();
    initPlatformState();
  }

  @override
  dispose() {
    smsContentFN.dispose();
    smsContentTC.dispose();
    super.dispose();
  }

  importSMS() {
    CommonFunctions.importSMS(smsContent).then((value) {
      if (value) {
        Get.back();
        showCustomSnackBar('import_sms_is_successful'.tr, isError: !value);
      } else {
        showCustomSnackBar('import_sms_is_not_successful'.tr, isError: !value);
      }
    });
  }
}
