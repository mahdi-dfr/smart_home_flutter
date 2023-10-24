import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:turkeysh_smart_home/Controllers/local_auth_controller.dart';
import 'package:turkeysh_smart_home/Controllers/theme_controller.dart';
import 'package:turkeysh_smart_home/Utils/app_constants.dart';
import 'package:turkeysh_smart_home/Views/base/custom_snackbar.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/setting_model.dart';

class SettingController extends GetxController {
  final SharedPreferences sharedPreferences;
  List<SettingModel> settingModels = [];
  late ThemeController _themeController;
  late LocalAuthController _authController;

  SettingController({required this.sharedPreferences}) {
    loadCurrentSetting();
  }

  init() {}

  @override
  void onInit() {
    _themeController = Get.find<ThemeController>();
    _authController = Get.find<LocalAuthController>();
    settingModels.add(SettingModel(
        onChangeOnOff: (val) async {
          //debugPrint(val.toString());
          if (val == true) {
            if (await LocalAuthController.isBiometricSupported()) {
              if (await LocalAuthController.canCheckBiometrics()) {
                _authController.toggleFingerPrint();
                loadCurrentSetting();
                update();
              } else {
                showCustomSnackBar('finger_print_cant_check'.tr, isError: true);
                loadCurrentSetting();
                update();
              }
            } else {
              showCustomSnackBar('finger_print_not_support'.tr, isError: true);
              loadCurrentSetting();
              update();
            }
          } else {
            _authController.toggleFingerPrint();
            loadCurrentSetting();
            update();
          }
        },
        settingTitle: 'finger_print_use',
        settingIcon: Icons.fingerprint,
        settingValue: getSharedPrefsData(AppConstants.fingerPrint),
        sharedKey: AppConstants.fingerPrint));
    /*settingModels.add(SettingModel(
        onChangeOnOff: (val) {},
        sharedKey: AppConstants.pattern,
        settingTitle: 'pattern_use',
        settingIcon: Icons.pattern,
        settingValue: getSharedPrefsData(AppConstants.pattern)));*/
    settingModels.add(SettingModel(
        onChangeOnOff: (val) {
          changeTheme();
        },
        sharedKey: AppConstants.theme,
        settingTitle: 'dark_mode',
        settingIcon: Icons.dark_mode,
        settingValue: getSharedPrefsData(AppConstants.theme)));
    settingModels.add(SettingModel(
        onChangeOnOff: (val) {
          changeInfoTour();
        },
        sharedKey: AppConstants.introTourKey,
        settingTitle: 'info_tour',
        settingIcon: Icons.info,
        settingValue:
            getSharedPrefsData(AppConstants.introTourKey, defaultVal: true)));
    settingModels.add(SettingModel(
        onChangeOnOff: (val) {
          changeAutoSend();
        },
        sharedKey: AppConstants.autoSendSMSKey,
        settingTitle: 'auto_send',
        settingIcon: Icons.email,
        settingValue:
            getSharedPrefsData(AppConstants.autoSendSMSKey, defaultVal: true)));
    super.onInit();
  }

  bool getSharedPrefsData(String sharedKey, {bool defaultVal = false}) {
    return sharedPreferences.getBool(sharedKey) ?? defaultVal;
  }

  void loadCurrentSetting() {
    for (int i = 0; i < settingModels.length; i++) {
      settingModels[i].settingValue =
          getSharedPrefsData(settingModels[i].sharedKey);
    }
  }

  void changeTheme() {
    _themeController.toggleTheme();
    loadCurrentSetting();
    update();
  }

  changeInfoTour() {
    _themeController.toggleIntroTourSetting();
    loadCurrentSetting();
    update();
  }

  changeAutoSend() {
    _themeController.toggleAutoSendSMS();
    loadCurrentSetting();
    update();
  }

  void changeLocalAuth() {}
}
