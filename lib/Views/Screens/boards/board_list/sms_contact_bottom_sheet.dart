import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttercontactpicker/fluttercontactpicker.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:turkeysh_smart_home/Controllers/boards_list_controller.dart';
import 'package:turkeysh_smart_home/Helpers/route_helper.dart';
import 'package:turkeysh_smart_home/Utils/app_colors.dart';
import 'package:turkeysh_smart_home/Utils/common_functions.dart';
import 'package:turkeysh_smart_home/Utils/dimensions.dart';
import 'package:turkeysh_smart_home/Utils/sms_functions.dart';
import 'package:turkeysh_smart_home/Views/base/custom_snackbar.dart';
import 'package:turkeysh_smart_home/Widgets/my_turkeysh_card.dart';
import 'package:turkeysh_smart_home/data/model/body/phone_number.dart';
import 'package:turkeysh_smart_home/data/model/db_models/sms_contact_entity.dart';

// ignore: must_be_immutable
class SMSContactBottomSheet extends StatelessWidget {
  int boardId;
  final BoardsListController myController;
  late List<ValueChanged<PhoneNumber>?> onChange;

  SMSContactBottomSheet(
      {Key? key, required this.boardId, required this.myController})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    ////debugPrint('media height32:' + Get.height.toString());
    ////debugPrint('media width34:' + Get.width.toString());
    return Container(
      width: Dimensions.webMaxWidth,
      height: Get.height * 0.8,
      padding:
          const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        color: Theme.of(context).cardColor,
      ),
      child: GetBuilder<BoardsListController>(builder: (controller) {
        return Column(mainAxisSize: MainAxisSize.max, children: [
          InkWell(
            onTap: () => Get.back(),
            child: const Icon(Icons.keyboard_arrow_down_rounded, size: 30),
          ),
          const SizedBox(height: Dimensions.paddingSizeExtraSmall),
          Expanded(
              child: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: Column(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.center,
              children: controller.smsContacts
                  .asMap()
                  .map((key, value) => MapEntry(
                      key,
                      MyTurkeyshCard(
                        myWidget: ExpansionTile(
                            maintainState: false,
                            title: Text(value.name ?? 'set_no_name'.tr),
                            subtitle: Text(MyPhoneNumber.fromJson(
                                            jsonDecode(value.phoneNumber!))
                                        .number ==
                                    ''
                                ? 'set_no_number'.tr
                                : MyPhoneNumber.fromJson(
                                        jsonDecode(value.phoneNumber!))
                                    .completeNumber),
                            leading: const Icon(Icons.contact_phone),
                            controlAffinity: ListTileControlAffinity.trailing,
                            children: <Widget>[
                              ExpansionTile(
                                      title: Text('change_contact'.tr),
//subtitle: Text('Leading expansion arrow icon'),
                                      leading: const Icon(Icons.contacts),
                                      controlAffinity:
                                          ListTileControlAffinity.trailing,
                                      children: <Widget>[
                                    CommonFunctions.myAppTextField(
                                        (p0) => null,
                                        TextFieldType.NAME,
                                        'get_contact_name'.tr,
                                        controller.contactNameTCList[key],
                                        valid: true,
                                        maxLength: 50),
                                    CommonFunctions.myAppPhoneField(
                                        textEditingController: controller
                                            .contactPNumberTCList[key],
                                        textInputType: const TextInputType
                                                .numberWithOptions(
                                            signed: false, decimal: false),
                                        onChangeCountry:
                                            controller.onChangeCountry[key],
                                        onChange:
                                            controller.onChangePhoneNumber[key],
                                        initialValue: controller
                                            .contactPhoneNumbers[key].number,
                                        initialCountryCode: controller
                                            .contactPhoneNumbers[key]
                                            .countryISOCode,
                                        label: 'get_contact_num'.tr,
                                        searchLabel: 'search_label'.tr,
                                        enable: true,
                                        invalidMessage: 'number_is_invalid'.tr),
                                    Row(
                                      mainAxisSize: MainAxisSize.max,
                                      children: [
                                        Visibility(
                                          visible: key != 0,
                                          child: Expanded(
                                            child: AppButton(
//child: Icon(Icons.change_circle),
                                              margin:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 5),
                                              color: Get.theme.primaryColor,
                                              textStyle:
                                                  Get.theme.textTheme.button,
                                              // Optional// Optional
                                              onTap: () async {
                                                showConfirmDialogCustom(
                                                    Get.context!,
                                                    positiveText: 'delete'.tr,
                                                    negativeText: 'cancel'.tr,
                                                    onAccept: (context) async {
                                                  PermissionStatus?
                                                      sendSMSPermissionStatus =
                                                      await Permission
                                                          .sms.status;
                                                  if (sendSMSPermissionStatus !=
                                                      PermissionStatus
                                                          .granted) {
                                                    if (await Permission.speech
                                                        .isPermanentlyDenied) {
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
                                                          PermissionStatus
                                                              .granted) {
                                                        String result =
                                                            await SMSFunctions
                                                                .instance
                                                                .dell1Contact(
                                                                    smsContactEntity:
                                                                        value);
                                                        if (result != '') {
                                                          var check =
                                                              await Get.toNamed(
                                                                  RouteHelper
                                                                      .getPinPutRoute(),
                                                                  arguments: {
                                                                'pin_code':
                                                                    result
                                                              });
                                                          bool checkCode =
                                                              (check == null)
                                                                  ? false
                                                                  : check;
                                                          if (checkCode) {
                                                            await SMSFunctions
                                                                .instance
                                                                .runQuery(
                                                                    result);
                                                          }
                                                        }
                                                      } else {
                                                        showCustomSnackBar(
                                                            'app_does_not_allow_to_send_sms'
                                                                .tr);
                                                      }
                                                    }
                                                  } else {
                                                    String result =
                                                        await SMSFunctions
                                                            .instance
                                                            .dell1Contact(
                                                                smsContactEntity:
                                                                    value);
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
                                                        await SMSFunctions
                                                            .instance
                                                            .runQuery(result);
                                                        showCustomSnackBar(
                                                            'contact_update_successfully'
                                                                .tr,
                                                            isError: false);
                                                        controller.update();
                                                      }
                                                    }
                                                  }
                                                  await controller
                                                      .updateContactBottomSheet(
                                                          boardId);
                                                },
                                                    title:
                                                        'delete_confirmation_question_text'
                                                            .tr,
                                                    dialogType:
                                                        DialogType.DELETE);
                                              },
                                              //text: "delete_contact".tr,
                                              child: const Icon(
                                                Icons.delete,
                                                color: appColorPrimaryLight,
                                              ),
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: AppButton(
                                            margin: const EdgeInsets.symmetric(
                                                horizontal: 5),
                                            enableScaleAnimation: true,
                                            color: Get.theme.primaryColor,
                                            textStyle:
                                                Get.theme.textTheme.button,
                                            // Optional
// Optional
                                            onTap: () async {
                                              final PhoneContact contact =
                                                  await FlutterContactPicker
                                                      .pickPhoneContact(
                                                          askForPermission:
                                                              true);
                                              controller.contactNameTCList[key]
                                                  .text = contact.fullName!;
                                              controller
                                                      .contactPhoneNumbers[key]
                                                      .number =
                                                  CommonFunctions.filterNumber(
                                                      contact.phoneNumber!
                                                          .number!);
                                              controller
                                                      .contactPNumberTCList[key]
                                                      .text =
                                                  CommonFunctions.filterNumber(
                                                      contact.phoneNumber!
                                                          .number!);
                                              /*debugPrint(controller
                                                  .contactPhoneNumbers[key]
                                                  .number);*/
                                              controller.update();
                                            },
                                            //text: "insert_contacts".tr,
                                            child: const Icon(
                                              Icons.contact_phone,
                                              color: appColorPrimaryLight,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                            child: AppButton(
//child: Icon(Icons.change_circle),
                                          margin: const EdgeInsets.symmetric(
                                              horizontal: 5),
                                          enableScaleAnimation: true,
                                          color: Get.theme.primaryColor,
                                          textStyle: Get.theme.textTheme.button,
                                          // Optional// Optional
                                          onTap: () async {
                                            showConfirmDialogCustom(
                                                Get.context!,
                                                positiveText: 'confirm'.tr,
                                                negativeText: 'cancel'.tr,
                                                onAccept: (context) async {
                                              if (controller
                                                          .contactNameTCList[
                                                              key]
                                                          .text !=
                                                      '' &&
                                                  controller
                                                          .contactPhoneNumbers[
                                                              key]
                                                          .number !=
                                                      '') {
                                                SmsContactEntity smsEntity =
                                                    value;
                                                smsEntity.name = controller
                                                    .contactNameTCList[key]
                                                    .text;
                                                smsEntity.phoneNumber =
                                                    jsonEncode(controller
                                                        .contactPhoneNumbers[
                                                            key]
                                                        .toJson());
                                                smsEntity.updatedAt =
                                                    DateTime.now()
                                                        .millisecondsSinceEpoch;
                                                smsEntity.active = true;
                                                PermissionStatus?
                                                    sendSMSPermissionStatus =
                                                    await Permission.sms.status;
                                                if (sendSMSPermissionStatus !=
                                                    PermissionStatus.granted) {
                                                  if (await Permission.speech
                                                      .isPermanentlyDenied) {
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
                                                        PermissionStatus
                                                            .granted) {
                                                      String result =
                                                          await SMSFunctions
                                                              .instance
                                                              .set1Contact(
                                                                  smsContactEntity:
                                                                      smsEntity);
                                                      if (result != '') {
                                                        var check =
                                                            await Get.toNamed(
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
                                                          await SMSFunctions
                                                              .instance
                                                              .runQuery(result);
                                                          controller.update();
                                                        }
                                                      }
                                                    } else {
                                                      showCustomSnackBar(
                                                          'app_does_not_allow_to_send_sms'
                                                              .tr);
                                                    }
                                                  }
                                                } else {
                                                  String result =
                                                      await SMSFunctions
                                                          .instance
                                                          .set1Contact(
                                                              smsContactEntity:
                                                                  smsEntity);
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
                                                      await SMSFunctions
                                                          .instance
                                                          .runQuery(result);
                                                      showCustomSnackBar(
                                                          'contact_update_successfully'
                                                              .tr,
                                                          isError: false);
                                                      controller.update();
                                                    }
                                                  }
                                                }
                                                await controller
                                                    .updateContactBottomSheet(
                                                        boardId);
                                              } else {
                                                showCustomSnackBar(
                                                    'name_phone_number_is_required'
                                                        .tr,
                                                    isError: true);
                                              }
                                            },
                                                title:
                                                    'confirm_confirmation_question_text'
                                                        .tr,
                                                dialogType:
                                                    DialogType.CONFIRMATION);
                                          },
                                          //text: "change_contacts".tr,
                                          child: const Icon(
                                            Icons.save,
                                            color: appColorPrimaryLight,
                                          ),
                                        )),
                                      ],
                                    )
                                  ])
                                  .paddingOnly(right: 20, left: 20, bottom: 10),
                            ]),
                      )))
                  .values
                  .toList(),
            ),
          )),
          Row(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: AppButton(
                  color: Get.theme.primaryColor,
                  textStyle: Get.theme.textTheme.button,
                  // Optional
                  text: "update_from_board".tr,
                  onTap: () {
                    showConfirmDialogCustom(Get.context!,
                        positiveText: 'update'.tr,
                        negativeText: 'cancel'.tr, onAccept: (context) async {
                      PermissionStatus? sendSMSPermissionStatus =
                          await Permission.sms.status;
                      if (sendSMSPermissionStatus != PermissionStatus.granted) {
                        if (await Permission.speech.isPermanentlyDenied) {
                          // The user opted to never again see the permission request dialog for this
                          // app. The only way to change the permission's status now is to let the
                          // user manually enable it in the system settings.
                          openAppSettings();
                        } else {
                          PermissionStatus permissionStatus =
                              await Permission.sms.request();
                          sendSMSPermissionStatus = permissionStatus;
                          if (sendSMSPermissionStatus ==
                              PermissionStatus.granted) {
                            String result = await SMSFunctions.instance
                                .readAllContactsOfGsmBoard(boardId: boardId);
                            if (result != '') {
                              var check = await Get.toNamed(
                                  RouteHelper.getWaitSMSRoute(),
                                  arguments: {'pin_code': result});
                              bool checkCode = (check == null) ? false : check;
                              if (checkCode) {
                                await SMSFunctions.instance.runQuery(result);
                              }
                            }
                          } else {
                            showCustomSnackBar(
                                'app_does_not_allow_to_send_sms'.tr);
                          }
                        }
                      } else {
                        String result = await SMSFunctions.instance
                            .readAllContactsOfGsmBoard(boardId: boardId);
                        if (result != '') {
                          var check = await Get.toNamed(
                              RouteHelper.getWaitSMSRoute(),
                              arguments: {'pin_code': result});
                          bool checkCode = (check == null) ? false : check;
                          if (checkCode) {
                            await SMSFunctions.instance.runQuery(result);
                            showCustomSnackBar('contact_update_successfully'.tr,
                                isError: false);
                            controller.update();
                          }
                        }
                      }
                      await controller.updateContactBottomSheet(boardId);
                    },
                        title: 'update_confirmation_question_text'.tr,
                        dialogType: DialogType.UPDATE);
                  },
                ).paddingSymmetric(
                    horizontal: Dimensions.paddingSizeExtraSmall,
                    vertical: Dimensions.paddingSizeExtraSmall),
              ),
              Expanded(
                child: AppButton(
                  color: Get.theme.primaryColor,
                  textStyle: Get.theme.textTheme.button,
                  // Optional
                  text: "delete_all".tr,
                  onTap: () {
                    showConfirmDialogCustom(Get.context!,
                        positiveText: 'delete'.tr,
                        negativeText: 'cancel'.tr, onAccept: (context) async {
                      PermissionStatus? sendSMSPermissionStatus =
                          await Permission.sms.status;
                      if (sendSMSPermissionStatus != PermissionStatus.granted) {
                        if (await Permission.speech.isPermanentlyDenied) {
                          // The user opted to never again see the permission request dialog for this
                          // app. The only way to change the permission's status now is to let the
                          // user manually enable it in the system settings.
                          openAppSettings();
                        } else {
                          PermissionStatus permissionStatus =
                              await Permission.sms.request();
                          sendSMSPermissionStatus = permissionStatus;
                          if (sendSMSPermissionStatus ==
                              PermissionStatus.granted) {
                            String result = await SMSFunctions.instance
                                .dellAllContact(boardId: boardId);
                            if (result != '') {
                              var check = await Get.toNamed(
                                  RouteHelper.getPinPutRoute(),
                                  arguments: {'pin_code': result});
                              bool checkCode = (check == null) ? false : check;
                              if (checkCode) {
                                await SMSFunctions.instance.runQuery(result);
                              }
                            }
                          } else {
                            showCustomSnackBar(
                                'app_does_not_allow_to_send_sms'.tr);
                          }
                        }
                      } else {
                        String result = await SMSFunctions.instance
                            .dellAllContact(boardId: boardId);
                        if (result != '') {
                          var check = await Get.toNamed(
                              RouteHelper.getPinPutRoute(),
                              arguments: {'pin_code': result});
                          bool checkCode = (check == null) ? false : check;
                          if (checkCode) {
                            await SMSFunctions.instance.runQuery(result);
                            showCustomSnackBar('contact_update_successfully'.tr,
                                isError: false);
                            controller.update();
                          }
                        }
                      }
                      await controller.updateContactBottomSheet(boardId);
                    },
                        title: 'delete_confirmation_question_text'.tr,
                        dialogType: DialogType.DELETE);
                  },
                ).paddingSymmetric(
                    horizontal: Dimensions.paddingSizeExtraSmall,
                    vertical: Dimensions.paddingSizeExtraSmall),
              ),
            ],
          ),
          const SizedBox(height: Dimensions.paddingSizeSmall),
        ]);
      }),
    );
  }
}
