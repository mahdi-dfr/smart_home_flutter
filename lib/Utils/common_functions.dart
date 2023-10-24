import 'dart:io';
import 'dart:math';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl_phone_field/countries.dart';
import 'package:intl_phone_field/country_picker_dialog.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:intl_phone_field/phone_number.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:path_provider/path_provider.dart';
import 'package:persian_datetime_picker/persian_datetime_picker.dart';
import 'package:showcaseview/showcaseview.dart';
import 'package:telephony/telephony.dart';
import 'package:turkeysh_smart_home/Controllers/device_list_controller.dart';
import 'package:turkeysh_smart_home/Controllers/theme_controller.dart';
import 'package:turkeysh_smart_home/Helpers/sms_helper_repo.dart';
import 'package:turkeysh_smart_home/Utils/app_sms_functions.dart';
import 'package:turkeysh_smart_home/Utils/styles.dart';
import 'package:turkeysh_smart_home/Views/base/custom_snackbar.dart';
import 'package:turkeysh_smart_home/data/model/db_models/boards_model_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/dimmer_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/relay_1_time_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/relay_3_time_entity.dart';
import 'dimensions.dart';

class CommonFunctions {
  static String getRandomString(int length) {
    const String chars =
        'AaBbCcDdEeFfGgHhIiJjKkLlMmNnOoPpQqRrSsTtUuVvWwXxYyZz1234567890';
    final Random rnd = Random();
    return String.fromCharCodes(Iterable.generate(
        length, (_) => chars.codeUnitAt(rnd.nextInt(chars.length))));
  }

  static Widget myAppTextField(
      Function(String?) onChangedFunc,
      TextFieldType textFieldType,
      String label,
      TextEditingController textEditingController,
      {bool enable = true,
      FocusNode? focusNode,
      String? Function(String?)? validationFunc,
      int? maxLength,
      Widget? suffix,
      bool? expands,
      int? maxLines,
      int? minLines,
      String? errorRequired,
      String? errorMinPass,
      bool? valid}) {
    return AppTextField(
      focus: focusNode,
      expands: expands,
      isValidationRequired: valid,
      maxLines: maxLines,
      minLines: minLines,
      errorMinimumPasswordLength: errorMinPass,
      errorThisFieldRequired: errorRequired,
      validator: validationFunc,
      maxLength: maxLength,
      enabled: enable,
      suffix: suffix,
      onChanged: onChangedFunc,
      textFieldType: textFieldType,
      controller: textEditingController,
      decoration: InputDecoration(
          label: Text(label), border: const OutlineInputBorder()),
    ).paddingAll(Dimensions.paddingSizeDefault);
  }

  static write2File({required String text}) async {
    final Directory directory = await getApplicationDocumentsDirectory();
    final File file = File('${directory.path}/my_file.txt');
    await file.writeAsString('$text\n', mode: FileMode.append);
  }

  /*static Future<String> _read() async {
    String text = '';
    try {
      final Directory directory = await getApplicationDocumentsDirectory();
      final File file = File('${directory.path}/my_file.txt');
      text = await file.readAsString();
    } catch (e) {
      print("Couldn't read file");
    }
    return text;
  }*/
  static Widget myAppPhoneField(
      {required TextInputType textInputType,
      required String label,
      required String searchLabel,
      TextEditingController? textEditingController,
      ValueChanged<PhoneNumber>? onChange,
      ValueChanged<Country>? onChangeCountry,
      String? invalidMessage,
      String? initialCountryCode,
      String? initialValue,
      bool enable = true,
      FocusNode? focusNode}) {
    return IntlPhoneField(
      focusNode: focusNode,
      initialValue: initialValue,
      controller: textEditingController,
      keyboardType: textInputType,
      enabled: enable,
      invalidNumberMessage: invalidMessage,
      initialCountryCode: initialCountryCode,
      pickerDialogStyle: PickerDialogStyle(
          searchFieldInputDecoration: InputDecoration(
        labelText: searchLabel,
        suffixIcon: const Icon(Icons.search),
        border: const OutlineInputBorder(
          borderSide: BorderSide(),
        ),
      )),
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(
          borderSide: BorderSide(),
        ),
      ),
      onChanged: onChange,
      inputFormatters: [
        FilteringTextInputFormatter.deny(RegExp(r"\s")),
        FilteringTextInputFormatter.digitsOnly,
      ],
      onCountryChanged: onChangeCountry,
    ).paddingAll(Dimensions.paddingSizeDefault);
  }

  static String? encodeQueryParameters(Map<String, String> params) {
    return params.entries
        .map((e) =>
            '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}')
        .join('&');
  }

  static Future<bool> sendSMSToBoard(String message, String phoneNumber) async {
    ThemeController themeController = Get.find<ThemeController>();
    final Telephony telephony = Telephony.instance;
    bool? permissionsGranted = await telephony.requestSmsPermissions;
    if (themeController.autoSendSMS) {
      if (permissionsGranted != null && permissionsGranted) {
        await telephony.sendSms(
            to: phoneNumber,
            message: message,
            statusListener: (SendStatus status) {
              // Handle the status
              if (status == SendStatus.SENT) {
                showCustomSnackBar('sms_sent'.tr, isError: false);
              } else {
                showCustomSnackBar('sms_delivered'.tr, isError: false);
              }
            });
      } else {
        showCustomSnackBar('sms_denied'.tr, title: 'sms_send_permission'.tr);
      }
      return true;
    } else {
      if (permissionsGranted != null && permissionsGranted) {
        await telephony.sendSmsByDefaultApp(to: phoneNumber, message: message);
      } else {
        showCustomSnackBar('sms_denied'.tr, title: 'sms_send_permission'.tr);
      }
      return true;
    }
    /*Uri smsUri = Uri(
      scheme: 'sms',
      path: phoneNumber,
      query: encodeQueryParameters(<String, String>{'body': message}),
    );
    try {
      if (await canLaunch(smsUri.toString())) {
        return await launch(smsUri.toString());
      }
      return false;
    } catch (e) {
      showCustomSnackBar('Some error occurred');
      return false;
    }*/
  }

  static Future<Jalali?> getPersianDateFromCal(
      BuildContext context, Jalali? initialDateTime) async {
    return await showModalBottomSheet<Jalali>(
      isDismissible: false,
      enableDrag: true,
      context: context,
      builder: (context) {
        Jalali? tempPickedDate = initialDateTime ?? Jalali.now();
        return SizedBox(
          height: 250,
          child: Column(
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  CupertinoButton(
                    child: Text(
                      'cancel'.tr,
                      style: Styles.instance.getHeaderFont(),
                    ),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                  CupertinoButton(
                    child: Text(
                      'confirm'.tr,
                      style: Styles.instance.getHeaderFont(),
                    ),
                    onPressed: () {
                      Navigator.of(context).pop(tempPickedDate ?? Jalali.now());
                    },
                  ),
                ],
              ),
              const Divider(
                height: 0,
                thickness: 1,
              ),
              Expanded(
                child: CupertinoTheme(
                  data: CupertinoThemeData(
                    textTheme: CupertinoTextThemeData(
                      dateTimePickerTextStyle: Styles.instance
                          .getHeaderFont()
                          .copyWith(
                              color: Get.theme.textTheme.bodyText1?.color),
                    ),
                  ),
                  child: PCupertinoDatePicker(
                    backgroundColor: Get.theme.backgroundColor,
                    initialDateTime: initialDateTime ?? Jalali.now(),
                    mode: PCupertinoDatePickerMode.dateAndTime,
                    use24hFormat: false,
                    onDateTimeChanged: (Jalali dateTime) {
                      tempPickedDate = dateTime;
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  static showCaseStart(BuildContext ctx, List<GlobalKey> keys) {
    ThemeController theme = Get.find();
    if (theme.introTour) {
      ShowCaseWidget.of(ctx).startShowCase(keys);
    }
  }

  static Future<TimeOfDay?> selectTime(
      BuildContext context, TimeOfDay selectedTime) async {
    return await showTimePicker(
      cancelText: 'cancel'.tr,
      confirmText: 'ok'.tr,
      hourLabelText: 'hour'.tr,
      minuteLabelText: 'minute'.tr,
      errorInvalidText: 'error_hour'.tr,
      helpText: 'help_text_hour'.tr,
      context: context,
      initialTime: selectedTime,
      initialEntryMode: TimePickerEntryMode.dial,
    );
  }

  static Path getPathAppBar(Size size) {
    Path path = Path();
    path.lineTo(-size.width / 1.33, 0);
    path.quadraticBezierTo(
        size.width / 2, size.height * 2, size.width + size.width / 1.4, 0);
    path.close();
    return path;
  }

  static Rect getOvalRect(Size size) {
    Rect fourthOvalRect = Rect.fromPoints(
      Offset(-size.width / 2.4, -size.width / 1.875),
      Offset(size.width / 1.34, size.height / 1.14),
    );
    return fourthOvalRect;
  }

  static String filterNumber(String s) {
    s = s.replaceAll(RegExp(r"\s+"), "");
    s = s.replaceAll('+98', '');
    if (s[0] == '0') {
      return s.substring(1);
    } else {
      return s;
    }
  }

  static Widget? getLeftCorner(BoardsModelEntity? board) {
    return board != null
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                ' ${board.boardName} (${board.uniqueID}) ',
                style: Get.theme.textTheme.bodySmall!
                    .copyWith(color: Get.theme.backgroundColor),
              ),
              Icon(
                Icons.sim_card,
                size: 15,
                color: Get.theme.backgroundColor,
              )
            ],
          )
        : null;
  }

  static Widget? getRightCorner(BoardsModelEntity? board) {
    return board != null
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.wifi,
                size: 15,
                color: Get.theme.backgroundColor,
              ),
              Text(
                ' ${board.boardName} (${board.uniqueID}) ',
                style: Get.theme.textTheme.bodySmall!
                    .copyWith(color: Get.theme.backgroundColor),
              )
            ],
          )
        : null;
  }

  static Future<bool> sendOnOffDevice(
      {required BuildContext context,
      required DeviceListController controller,
      required int deviceKindId,
      required int deviceKindIdId,
      required int boardId,
      required int nodeUniqueId,
      required bool val}) async {
    bool? resultDialog = await showConfirmDialogCustom(context,
        title: "set_device_on_off".tr,
        dialogType: DialogType.ACCEPT,
        onAccept: (context) async {
          bool res = await controller.sendOnOff(
              devTypeId: deviceKindId,
              devTypeIdId: deviceKindIdId,
              boardId: boardId,
              nodeUniqueId: nodeUniqueId,
              onOff: val);
          if (res) {
            showCustomSnackBar('On/Off_has_been_sent'.tr, isError: false);
          } else {
            showCustomSnackBar('On/Off_has_not_been_sent'.tr, isError: true);
          }
          return res;
        },
        negativeText: 'cancel'.tr,
        positiveText: 'confirm'.tr,
        onCancel: (context) {
          return false;
        });
    debugPrint('result_dialog:$resultDialog');
    return resultDialog ?? false;
  }

  static Future<bool> importSMS(String smsContent) async {
    bool result = true;
    List<String> splitSmsContent = smsContent.split('\n');
    splitSmsContent = splitSmsContent[1].split('#');
    //debugPrint(splitSmsContent.toString());
    bool? queryIsRun = await SMSHelperRepo.instance
        .queryIsRun(sendCode: (splitSmsContent[0].toInt() - 100000));
    if (queryIsRun == null) {
      showCustomSnackBar('message_is_not_verify'.tr, isError: true);
      result = false;
    } else if (queryIsRun) {
      showCustomSnackBar('message_updated_already'.tr, isError: true);
      result = false;
    } else {
      await SMSHelperRepo.instance
          .runQuery(sendCode: (splitSmsContent[0].toInt() - 100000));
      switch (splitSmsContent[1]) {
        case AppSMSCoding.readAllSensorsOf1SensorBoard:
          {
            int boardUniqueId = splitSmsContent[2].toInt();
            List<int> sensorsVal = [];
            for (int i = 0; i < splitSmsContent[3].length / 2; i++) {
              sensorsVal
                  .add(splitSmsContent[3].substring(i * 2, i * 2 + 2).toInt());
              //debugPrint('sensorValues:' + sensorsVal.toString());
            }
            result = result &&
                await SMSHelperRepo.instance.updateSensors(
                    sensorBoardUnique: boardUniqueId, sensorsVal: sensorsVal);
          }
          break;
        case AppSMSCoding.readAllContactsOfGsmBoard:
          {
            //debugPrint('Im am here');
            int boardUniqueId = splitSmsContent[2].toInt();
            List<String> contactsVal = [];
            for (int i = 0; i < splitSmsContent[3].length / 10; i++) {
              /*debugPrint('num1' +
                  splitSmsContent[3].substring(
                      i * 10,
                      (i == splitSmsContent[3].length / 10 - 1)
                          ? null
                          : (i + 1) * 10));*/
              contactsVal.add(splitSmsContent[3].substring(
                  i * 10,
                  (i == splitSmsContent[3].length / 10 - 1)
                      ? null
                      : (i + 1) * 10));
              //debugPrint('contactValues:' + contactsVal.toString());
            }
            result = result &&
                await SMSHelperRepo.instance.updateContacts(
                    gsmBoardUnique: boardUniqueId, contactsVal: contactsVal);
          }
          break;
        case AppSMSCoding.readDimmerBoard:
          {
            int dimmerUniqueId = splitSmsContent[2].toInt();
            bool isOn = splitSmsContent[3].substring(0, 1).toInt() != 0;
            int val = splitSmsContent[3].substring(1).toInt();
            DimmerEntity dimmerEntity = DimmerEntity(isOn: isOn, value: val);
            result = result &&
                await SMSHelperRepo.instance.updateDimmer(
                    dimmerBoardUnique: dimmerUniqueId, dimmer: dimmerEntity);
          }
          break;
        case AppSMSCoding.readRelay1TimeBoard:
          {
            int boardUniqueId = splitSmsContent[2].toInt();
            for (int y = 0; y < 12; y++) {
              result = result &&
                  await SMSHelperRepo.instance.updateRelay1Time(
                      boardUnique: boardUniqueId,
                      relay1time: Relay1TimeEntity.formSMSString(
                          smsStringChar: splitSmsContent[y + 3]),
                      relayUniqueId: y + 1);
            }
          }
          break;
        case AppSMSCoding.readAllConfigurationOfGsmBoard:
          {
            int boardUniqueId = splitSmsContent[2].toInt();
            List<bool> settingValues = [];
            for (int i = 0; i < splitSmsContent[3].length; i++) {
              settingValues.add(splitSmsContent[3].substring(i, i + 1) != '0');
              debugPrint('settingValues:$settingValues');
            }
            result = result &&
                await SMSHelperRepo.instance.updateSettingOfGsm(
                    gsmBoardUnique: boardUniqueId, settingVal: settingValues);
            result = result &&
                await SMSHelperRepo.instance.updateRelay3TimeOfGsm(
                    gsmBoardUnique: boardUniqueId,
                    relay3time: Relay3TimeEntity.formSMSString(
                        smsStringChar: splitSmsContent[4]),
                    relayUniqueId: 1);
            result = result &&
                await SMSHelperRepo.instance.updateRelay3TimeOfGsm(
                    gsmBoardUnique: boardUniqueId,
                    relay3time: Relay3TimeEntity.formSMSString(
                        smsStringChar: splitSmsContent[5]),
                    relayUniqueId: 2);
            List<bool> motionValues = [];
            for (int i = 0; i < splitSmsContent[6].length; i++) {
              motionValues.add(splitSmsContent[6].substring(i, i + 1) != '0');
              debugPrint('motionValues:$motionValues');
            }
            result = result &&
                await SMSHelperRepo.instance.updateMotionDetectorsOfGsm(
                    gsmBoardUnique: boardUniqueId,
                    motionDetectorsVal: motionValues);
          }
          break;
      }
    }
    return result;
  }
}
