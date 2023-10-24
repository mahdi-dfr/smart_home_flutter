import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:telephony/telephony.dart';
import 'package:turkeysh_smart_home/Controllers/local_auth_controller.dart';
import 'package:turkeysh_smart_home/Helpers/database_helper.dart';
import 'package:turkeysh_smart_home/Helpers/notification_helper.dart';
import 'package:url_strategy/url_strategy.dart';
import 'Controllers/localization_controller.dart';
import 'Controllers/theme_controller.dart';
import 'Helpers/get_di.dart' as di;
import 'Helpers/route_helper.dart';
import 'Theme/dark_theme.dart';
import 'Theme/light_theme.dart';
import 'Utils/app_constants.dart';
import 'Utils/messages.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

backgroundMessageHandler(SmsMessage message) async {
  //Handle background message
}

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  setOrientationPortrait();
  setPathUrlStrategy();
  await initialize();
  Map<String, Map<String, String>> _languages = await di.init();
  await DatabaseHelper.instance.initData();
  try {
    if (GetPlatform.isMobile) {
      final RemoteMessage? remoteMessage =
          await FirebaseMessaging.instance.getInitialMessage();
      await NotificationHelper.initialize(flutterLocalNotificationsPlugin);
      //FirebaseMessaging.onBackgroundMessage(myBackgroundMessageHandler);
    }
  } catch (e) {}
  runApp(MyApp(languages: _languages));
}

class MyApp extends StatelessWidget {
  final Map<String, Map<String, String>>? languages;

  const MyApp({Key? key, required this.languages}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ThemeController>(builder: (themeController) {
      return GetBuilder<LocalizationController>(builder: (localizeController) {
        return GetBuilder<LocalAuthController>(builder: (authController) {
          return GetMaterialApp(
            title: AppConstants.mainAppName,
            debugShowCheckedModeBanner: false,
            navigatorKey: Get.key,
            // scrollBehavior: MaterialScrollBehavior().copyWith(
            //   dragDevices: {PointerDeviceKind.mouse, PointerDeviceKind.touch},
            // ),
            //smartManagement: SmartManagement.keepFactory,
            theme: light2,
            darkTheme: dark2,
            themeMode: ThemeMode.system,
            locale: localizeController.locale,
            translations: Messages(languages: languages!),
            fallbackLocale: Locale(AppConstants.languages[0].languageCode,
                AppConstants.languages[0].countryCode),
            initialRoute: authController.activeFingerPrint
                ? RouteHelper.getLocalAuthenticationRoute(from: 'start')
                : RouteHelper.getInitialRoute(),
            getPages: RouteHelper.routes,
            defaultTransition: Transition.topLevel,
            transitionDuration: const Duration(milliseconds: 500),
          );
        });
      });
    });
  }

}
