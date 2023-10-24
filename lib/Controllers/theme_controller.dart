import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:turkeysh_smart_home/Helpers/route_helper.dart';
import 'package:turkeysh_smart_home/Utils/app_constants.dart';

class ThemeController extends SuperController implements GetxService {
  final SharedPreferences sharedPreferences;

  ThemeController({required this.sharedPreferences}) {
    _loadCurrentTheme();
    _loadCurrentIntro();
    _loadCurrentAutoSendSMS();
  }

  bool _darkTheme = false;
  bool _introTour = true;
  bool _autoSendSMS = true;

  bool get darkTheme => _darkTheme;

  bool get introTour => _introTour;

  bool get autoSendSMS => _autoSendSMS;

  void toggleTheme() {
    _darkTheme = !_darkTheme;
    sharedPreferences.setBool(AppConstants.theme, _darkTheme);
    Get.changeThemeMode(_darkTheme ? ThemeMode.dark : ThemeMode.light);
    update();
  }

  void toggleIntroTourSetting() {
    _introTour = !_introTour;
    sharedPreferences.setBool(AppConstants.introTourKey, _introTour);
    update();
  }

  void toggleAutoSendSMS() {
    _autoSendSMS = !_autoSendSMS;
    sharedPreferences.setBool(AppConstants.autoSendSMSKey, _autoSendSMS);
    update();
  }

  void _loadCurrentIntro() async {
    _introTour = sharedPreferences.getBool(AppConstants.introTourKey) ?? true;
    update();
  }

  void _loadCurrentTheme() async {
    _darkTheme = sharedPreferences.getBool(AppConstants.theme) ?? false;
    Get.changeThemeMode(_darkTheme ? ThemeMode.dark : ThemeMode.light);
    update();
  }

  void _loadCurrentAutoSendSMS() async {
    _autoSendSMS =
        sharedPreferences.getBool(AppConstants.autoSendSMSKey) ?? true;
    update();
  }

  @override
  void onDetached() {
    // TODO: implement onDetached
    //debugPrint('onDetached');
  }

  @override
  void onInactive() {
    // TODO: implement onInactive
    debugPrint('onInactive');
    debugPrint('cur:' + Get.currentRoute);
    debugPrint('pre:' + Get.previousRoute);
    if (sharedPreferences.getBool(AppConstants.fingerPrint) ?? false) {
      if (!(Get.previousRoute.contains(RouteHelper.localAuth))) {
        Get.offAllNamed(RouteHelper.getLocalAuthenticationRoute(from: 'pause'));
      }
    }
  }

  @override
  void onPaused() {
    // TODO: implement onPaused
    //debugPrint('onPaused');
    if (sharedPreferences.getBool(AppConstants.fingerPrint) ?? false) {
      //debugPrint(Get.currentRoute);
      //debugPrint(Get.previousRoute);
      //debugPrint((Get.currentRoute.contains(RouteHelper.localAuth)).toString());
      //debugPrint((RouteHelper.localAuth).toString());
      if (!(Get.currentRoute.contains(RouteHelper.localAuth))) {
        //debugPrint('mostafa');
        Get.toNamed(RouteHelper.getLocalAuthenticationRoute(from: 'pause'));
      }
    }
  }

  @override
  void onResumed() {
    //debugPrint('onResumed');
  }
}
