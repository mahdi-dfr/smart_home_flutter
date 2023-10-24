import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:turkeysh_smart_home/Controllers/local_auth_controller.dart';
import 'package:turkeysh_smart_home/Controllers/localization_controller.dart';
import 'package:turkeysh_smart_home/Controllers/theme_controller.dart';
import 'package:turkeysh_smart_home/Utils/app_constants.dart';
import 'package:turkeysh_smart_home/data/model/response/language_model.dart';
import 'package:turkeysh_smart_home/data/repository/language_repo.dart';

Future<Map<String, Map<String, String>>> init() async {
  // Core
  final sharedPreferences = await SharedPreferences.getInstance();

  //Get.lazyPut(() => HomeController());

  Get.lazyPut(() => sharedPreferences);
  Get.lazyPut(() => LanguageRepo());
  // Controller
  Get.lazyPut(() => ThemeController(sharedPreferences: Get.find()));
  Get.lazyPut(() => LocalizationController(sharedPreferences: Get.find()));
  Get.lazyPut(() => LocalAuthController(sharedPreferences: Get.find()));
  // Retrieving localized data
  Map<String, Map<String, String>> _languages = {};
  for (LanguageModel languageModel in AppConstants.languages) {
    String jsonStringValues = await rootBundle
        .loadString('assets/language/${languageModel.languageCode}.json');
    Map<String, dynamic> _mappedJson = json.decode(jsonStringValues);
    Map<String, String> _json = {};
    _mappedJson.forEach((key, value) {
      _json[key] = value.toString();
    });
    _languages['${languageModel.languageCode}_${languageModel.countryCode}'] =
        _json;
  }
  return _languages;
}
