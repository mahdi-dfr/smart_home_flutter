import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:turkeysh_smart_home/Controllers/localization_controller.dart';
import 'package:turkeysh_smart_home/Utils/dimensions.dart';

class Styles {
  LocalizationController localizationController = Get.find();

  Styles._privateConstructor();

  static final Styles instance = Styles._privateConstructor();

  String? getFontFamily() {
    /*debugPrint(
        'FontFamily:' + (localizationController.isLtr ? 'Roboto' : 'IranSans'));*/
    return localizationController.isLtr ? 'Roboto' : 'IranSans';
  }

  TextStyle getNormalFont() {
    return TextStyle(
        fontFamily: localizationController.isLtr ? 'Roboto' : 'IranSans',
        fontWeight: FontWeight.normal,
        fontSize: Dimensions.fontSizeSmall);
  }

  TextStyle getHeaderFont() {
    return TextStyle(
        fontFamily: localizationController.isLtr ? 'Roboto' : 'IranSans',
        fontWeight: FontWeight.w500,
        fontSize: Dimensions.fontSizeDefault);
  }

  TextStyle getTopHeaderFont() {
    ////debugPrint('isLtr:' + localizationController.isLtr.toString());
    return TextStyle(
        fontFamily: localizationController.isLtr ? 'Roboto' : 'Lalezar',
        fontSize: Dimensions.fontSizeOverLarge);
  }

  static final robotoRegular = TextStyle(
    fontFamily: 'Roboto',
    fontWeight: FontWeight.w400,
    fontSize: Dimensions.fontSizeDefault,
  );
  static final robotoMedium = TextStyle(
    fontFamily: 'Roboto',
    fontWeight: FontWeight.w500,
    fontSize: Dimensions.fontSizeDefault,
  );
  static final robotoBold = TextStyle(
    fontFamily: 'Roboto',
    fontWeight: FontWeight.w700,
    fontSize: Dimensions.fontSizeDefault,
  );
  static final robotoBlack = TextStyle(
    fontFamily: 'Roboto',
    fontWeight: FontWeight.w900,
    fontSize: Dimensions.fontSizeDefault,
  );
}
