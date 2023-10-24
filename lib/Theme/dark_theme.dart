import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:turkeysh_smart_home/Utils/app_colors.dart';
import 'package:turkeysh_smart_home/Utils/dimensions.dart';
import 'package:turkeysh_smart_home/Utils/styles.dart';

ThemeData dark = ThemeData(
  fontFamily: 'Roboto',
  primaryColor: const Color(0xFFffbd5c),
  secondaryHeaderColor: const Color(0xFF009f67),
  disabledColor: const Color(0xffa2a7ad),
  backgroundColor: const Color(0xFF343636),
  errorColor: const Color(0xFFdd3135),
  brightness: Brightness.dark,
  hintColor: const Color(0xFFbebebe),
  cardColor: Colors.black,
  colorScheme: const ColorScheme.dark(
      primary: Color(0xFFffbd5c), secondary: Color(0xFFffbd5c)),
  textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(primary: const Color(0xFFffbd5c))),
);
ThemeData dark2 = ThemeData(
  floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: appColorPrimary, foregroundColor: appLayoutBackground),
  backgroundColor: appBackgroundColorDark,
  scaffoldBackgroundColor: appBackgroundColorDark,
  highlightColor: appBackgroundColorDark,
  errorColor: const Color(0xFFCF6676),
  appBarTheme: const AppBarTheme(
    color: appBackgroundColorDark,
    systemOverlayStyle:
        SystemUiOverlayStyle(statusBarIconBrightness: Brightness.light),
  ),
  primaryColor: appColorPrimary,
  dividerColor: const Color(0xFFDADADA).withOpacity(0.3),
  primaryColorDark: appColorPrimary,
  textSelectionTheme: const TextSelectionThemeData(cursorColor: Colors.white),
  hoverColor: Colors.black12,
  fontFamily: Styles.instance.getFontFamily(),
  buttonTheme: const ButtonThemeData(
    buttonColor: appColorPrimary,
  ),
  bottomSheetTheme:
      const BottomSheetThemeData(backgroundColor: appBackgroundColorDark),
  primaryTextTheme: TextTheme(
      headline6: primaryTextStyle(color: Colors.white),
      overline: primaryTextStyle(color: Colors.white)),
  cardTheme: CardTheme(
      clipBehavior: Clip.antiAliasWithSaveLayer,
      shadowColor: appColorPrimary.withOpacity(0.4),
      elevation: Dimensions.cardElevationNormal,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
      )),
  cardColor: appSecondaryBackgroundColor,
  iconTheme: const IconThemeData(color: whiteColor),
  textTheme: TextTheme(
    bodyText1: Styles.instance
        .getNormalFont()
        .copyWith(color: appTextColorPrimaryDark),
    button: Styles.instance.getHeaderFont().copyWith(color: Colors.white),
    headline6: const TextStyle(color: whiteColor),
    subtitle2: const TextStyle(color: Colors.white54),
  ),
  visualDensity: VisualDensity.adaptivePlatformDensity,
  colorScheme: const ColorScheme.dark(
      primary: appColorPrimary, primaryContainer: appColorPrimary),
).copyWith(
  pageTransitionsTheme: const PageTransitionsTheme(
      builders: <TargetPlatform, PageTransitionsBuilder>{
        TargetPlatform.android: OpenUpwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.linux: OpenUpwardsPageTransitionsBuilder(),
        TargetPlatform.macOS: OpenUpwardsPageTransitionsBuilder(),
      }),
);
