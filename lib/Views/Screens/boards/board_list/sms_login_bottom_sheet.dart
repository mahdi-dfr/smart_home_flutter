import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl_phone_field/countries.dart';
import 'package:intl_phone_field/phone_number.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:turkeysh_smart_home/Controllers/boards_list_controller.dart';
import 'package:turkeysh_smart_home/Helpers/route_helper.dart';
import 'package:turkeysh_smart_home/Helpers/setting_helper_repo.dart';
import 'package:turkeysh_smart_home/Utils/common_functions.dart';
import 'package:turkeysh_smart_home/Utils/dimensions.dart';
import 'package:turkeysh_smart_home/Utils/sms_functions.dart';
import 'package:turkeysh_smart_home/Views/base/custom_snackbar.dart';
import 'package:turkeysh_smart_home/data/model/body/phone_number.dart';

class SMSLoginBottomSheet extends StatelessWidget {
  final BoardsListController controller;

  const SMSLoginBottomSheet({Key? key, required this.controller})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    //debugPrint(Get.height.toString());
    return Container(
      width: Dimensions.webMaxWidth,
      height: Get.height * .5,
      padding:
          const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        color: Theme.of(context).cardColor,
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        InkWell(
          onTap: () => Get.back(),
          child: const Icon(Icons.keyboard_arrow_down_rounded, size: 30),
        ),
        const SizedBox(height: Dimensions.paddingSizeExtraSmall),
        Expanded(
            child: SingleChildScrollView(
          child: Card(
            child: Column(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ExpansionTile(
                    title: Text(MyPhoneNumber.fromJson(jsonDecode(
                                    controller.smsLoginEntity.number!))
                                .completeNumber ==
                            ''
                        ? 'set_no_number'.tr
                        : MyPhoneNumber.fromJson(
                                jsonDecode(controller.smsLoginEntity.number!))
                            .completeNumber),
                    //subtitle: Text('Leading expansion arrow icon'),
                    leading: const Icon(Icons.verified_user),
                    controlAffinity: ListTileControlAffinity.trailing,
                    children: <Widget>[
                      ExpansionTile(
                          title: Text('set_number'.tr),
                          //subtitle: Text('Leading expansion arrow icon'),
                          leading: const Icon(Icons.sim_card),
                          controlAffinity: ListTileControlAffinity.trailing,
                          children: <Widget>[
                            CommonFunctions.myAppPhoneField(
                                onChangeCountry: onChangeCountry,
                                onChange: onChangePhoneNumber,
                                searchLabel: 'search_label'.tr,
                                invalidMessage: 'number_is_invalid'.tr,
                                label: 'set_phone_number'.tr,
                                initialValue: controller.phoneNumber.number,
                                initialCountryCode:
                                    controller.phoneNumber.countryISOCode,
                                focusNode: controller.setPhoneNumberFN,
                                textInputType:
                                    const TextInputType.numberWithOptions(
                                        decimal: false, signed: true),
                                enable: true),
                            Row(
                              mainAxisSize: MainAxisSize.max,
                              children: [
                                Expanded(
                                  child: AppButton(
                                    width: Get.width,
                                    text: "submit".tr,
                                    color: Get.theme.primaryColor,
                                    textStyle: Get.theme.textTheme.button,
                                    // Optional                                    // Optional
                                    onTap: () async {
                                      bool result = await SettingHelperRepo
                                          .instance
                                          .putPhoneNumber(
                                              loginEntity:
                                                  controller.smsLoginEntity,
                                              phoneNumber: jsonEncode(controller
                                                  .phoneNumber
                                                  .toJson()));
                                      if (result) {
                                        Get.back();
                                        showCustomSnackBar(
                                            'phone_number_updated'.tr,
                                            isError: !result);
                                        controller.update();
                                      } else {
                                        showCustomSnackBar(
                                            'phone_number_not_updated'.tr,
                                            isError: !result);
                                      }
                                    },
                                  ),
                                )
                              ],
                            )
                          ]).paddingOnly(right: 20, left: 20, bottom: 10),
                      ExpansionTile(
                          title: Text('change_password'.tr),
                          //subtitle: Text('Leading expansion arrow icon'),
                          leading: const Icon(Icons.lock),
                          controlAffinity: ListTileControlAffinity.trailing,
                          children: <Widget>[
                            CommonFunctions.myAppTextField(
                                (p0) => null,
                                TextFieldType.PASSWORD,
                                'get_password'.tr,
                                controller.passwordTC,
                                valid: true,
                                maxLength: 6,
                                focusNode: controller.passwordFN,
                                errorMinPass: 'password_length'.tr),
                            CommonFunctions.myAppTextField(
                                (p0) => null,
                                TextFieldType.PASSWORD,
                                'get_new_password'.tr,
                                controller.newPasswordTC,
                                valid: true,
                                focusNode: controller.newPasswordFN,
                                maxLength: 6,
                                errorMinPass: 'password_length'.tr),
                            Row(
                              mainAxisSize: MainAxisSize.max,
                              children: [
                                Expanded(
                                  child: AppButton(
                                    width: Get.width,
                                    text: "change".tr,
                                    color: Get.theme.primaryColor,
                                    textStyle: Get.theme.textTheme.button,
                                    // Optional                                    // Optional
                                    onTap: () async {
                                      if (controller.smsLoginEntity.password ==
                                          controller.passwordTC.text) {
                                        if (controller
                                                .newPasswordTC.text.length ==
                                            6) {
                                          controller.smsLoginEntity.password =
                                              controller.newPasswordTC.text;
                                          PermissionStatus?
                                              sendSMSPermissionStatus =
                                              await Permission.sms.status;
                                          if (sendSMSPermissionStatus !=
                                              PermissionStatus.granted) {
                                            if (await Permission
                                                .speech.isPermanentlyDenied) {
                                              // The user opted to never again see the permission request dialog for this
                                              // app. The only way to change the permission's status now is to let the
                                              // user manually enable it in the system settings.
                                              openAppSettings();
                                            } else {
                                              PermissionStatus
                                                  permissionStatus =
                                                  await Permission.sms
                                                      .request();
                                              sendSMSPermissionStatus =
                                                  permissionStatus;
                                              if (sendSMSPermissionStatus ==
                                                  PermissionStatus.granted) {
                                                String result = await SMSFunctions
                                                    .instance
                                                    .setNewPassword(
                                                        smsLoginEntity:
                                                            controller
                                                                .smsLoginEntity);
                                                if (result != '') {
                                                  var check = await Get.toNamed(
                                                      RouteHelper
                                                          .getPinPutRoute(),
                                                      arguments: {
                                                        'pin_code': result
                                                      });
                                                  bool checkCode =
                                                      (check == null)
                                                          ? false
                                                          : check;
                                                  if (checkCode) {
                                                    await SMSFunctions.instance
                                                        .runQuery(result);
                                                  }
                                                }
                                              } else {
                                                showCustomSnackBar(
                                                    'app_does_not_allow_to_send_sms'
                                                        .tr,
                                                    isError: true);
                                              }
                                            }
                                          } else {
                                            String result = await SMSFunctions
                                                .instance
                                                .setNewPassword(
                                                    smsLoginEntity: controller
                                                        .smsLoginEntity);
                                            if (result != '') {
                                              var check = await Get.toNamed(
                                                  RouteHelper.getPinPutRoute(),
                                                  arguments: {
                                                    'pin_code': result
                                                  });
                                              bool checkCode = (check == null)
                                                  ? false
                                                  : check;
                                              if (checkCode) {
                                                await SMSFunctions.instance
                                                    .runQuery(result);
                                                Get.back();
                                                controller.passwordTC.text = '';
                                                controller.newPasswordTC.text =
                                                    '';
                                                showCustomSnackBar(
                                                    'phone_number_updated'.tr,
                                                    isError: false);
                                                controller.update();
                                              }
                                            }
                                          }
                                        } else {
                                          showCustomSnackBar(
                                              'new_password_must_be_6_characters'
                                                  .tr,
                                              isError: true);
                                          controller.newPasswordFN
                                              .requestFocus();
                                          controller.update();
                                        }
                                      } else {
                                        showCustomSnackBar(
                                            'current_pass_not_correct'.tr,
                                            isError: true);
                                        controller.passwordFN.requestFocus();
                                        controller.update();
                                      }
                                    },
                                  ),
                                )
                              ],
                            )
                          ]).paddingOnly(right: 20, left: 20, bottom: 10)
                    ]),
              ],
            ),
            elevation: Dimensions.elevationAppBar,
          ),
        )),
        const SizedBox(height: Dimensions.paddingSizeSmall),
      ]),
    );
  }

  onChangePhoneNumber(PhoneNumber phone) {
    controller.phoneNumber = MyPhoneNumber.fromPhoneNumber(phone);
    controller.update();
  }

  //debugPrint(phone.toString());
  onChangeCountry(Country country) {
    controller.phoneNumber.countryISOCode = country.code;
    controller.phoneNumber.countryCode = country.dialCode;
    controller.update();
  }
}
