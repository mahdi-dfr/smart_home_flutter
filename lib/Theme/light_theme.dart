import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:turkeysh_smart_home/Utils/app_colors.dart';
import 'package:turkeysh_smart_home/Utils/dimensions.dart';
import 'package:turkeysh_smart_home/Utils/styles.dart';

/*ThemeData light = ThemeData(
  fontFamily: 'Roboto',
  primaryColor: const Color(0xFFFF0000),
  secondaryHeaderColor: const Color(0xFF1ED7AA),
  disabledColor: const Color(0xFFBABFC4),
  backgroundColor: const Color(0xFFF3F3F3),
  appBarTheme: const AppBarTheme(backgroundColor: Colors.red),
  errorColor: const Color(0xFFE84D4F),
  brightness: Brightness.light,
  hintColor: const Color(0xFF9F9F9F),
  cardColor: Colors.white,
  colorScheme: const ColorScheme.light(
      primary: Color(0xFFFF0000), secondary: Color(0xFFFF0000)),
  textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(primary: const Color(0xFFFF0000))),
);*/
ThemeData light2 = ThemeData(
  floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: appColorPrimary, foregroundColor: appLayoutBackground),
  disabledColor: disabledColor,
  backgroundColor: backgroundColor,
  scaffoldBackgroundColor: scaffoldLightColor,
  primaryColor: appColorPrimary,
  primaryColorDark: appColorPrimary,
  errorColor: Colors.red,
  fontFamily: Styles.instance.getFontFamily(),
  hoverColor: Colors.white54,
  dividerColor: viewLineColor,
  appBarTheme: const AppBarTheme(
    color: appColorPrimary,
    systemOverlayStyle:
        SystemUiOverlayStyle(statusBarIconBrightness: Brightness.dark),
  ),
  textSelectionTheme: const TextSelectionThemeData(cursorColor: Colors.black),
  colorScheme: const ColorScheme.light(
      primary: appColorPrimary, primaryContainer: appColorPrimary),
  cardTheme: CardTheme(
      clipBehavior: Clip.antiAliasWithSaveLayer,
      shadowColor: appColorPrimary.withOpacity(0.4),
      elevation: Dimensions.cardElevationNormal,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
      )),
  cardColor: Colors.white,
  iconTheme: const IconThemeData(color: textPrimaryColor),
  buttonTheme: const ButtonThemeData(
    buttonColor: appColorPrimary,
  ),
  bottomSheetTheme: const BottomSheetThemeData(backgroundColor: whiteColor),
  textTheme: TextTheme(
    bodyText1:
        Styles.instance.getNormalFont().copyWith(color: appTextColorPrimary),
    button: Styles.instance.getHeaderFont().copyWith(color: Colors.white),
    headline6: const TextStyle(color: textPrimaryColor),
    subtitle2: const TextStyle(color: textSecondaryColor),
  ),
  visualDensity: VisualDensity.adaptivePlatformDensity,
).copyWith(
  pageTransitionsTheme: const PageTransitionsTheme(
      builders: <TargetPlatform, PageTransitionsBuilder>{
        TargetPlatform.android: OpenUpwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.linux: OpenUpwardsPageTransitionsBuilder(),
        TargetPlatform.macOS: OpenUpwardsPageTransitionsBuilder(),
      }),
);
