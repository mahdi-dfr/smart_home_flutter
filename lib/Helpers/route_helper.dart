import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:turkeysh_smart_home/Bindings/total_bindings.dart';
import 'package:turkeysh_smart_home/Views/Screens/auth/auth_screen.dart';
import 'package:turkeysh_smart_home/Views/Screens/boards/board_detail_list/board_detail_list_screen.dart';
import 'package:turkeysh_smart_home/Views/Screens/boards/board_input/board_input_screen.dart';
import 'package:turkeysh_smart_home/Views/Screens/condition_setters/input/condition_setter_input_screen.dart';
import 'package:turkeysh_smart_home/Views/Screens/condition_setters/list/condition_setter_list_screen.dart';
import 'package:turkeysh_smart_home/Views/Screens/dashboard/dashboard_screen.dart';
import 'package:turkeysh_smart_home/Views/Screens/devices/device_list/device_list_screen.dart';
import 'package:turkeysh_smart_home/Views/Screens/language/language_screen.dart';
import 'package:turkeysh_smart_home/Views/Screens/pinput/pin_put_screen.dart';
import 'package:turkeysh_smart_home/Views/Screens/rooms/add_new_room.dart';
import 'package:turkeysh_smart_home/Views/Screens/scenario/input/scenario_input_screen.dart';
import 'package:turkeysh_smart_home/Views/Screens/scenario/list/scenario_list_screen.dart';
import 'package:turkeysh_smart_home/Views/Screens/setting/gsm_setting_screen.dart';
import 'package:turkeysh_smart_home/Views/Screens/setting/setting_screen.dart';
import 'package:turkeysh_smart_home/Views/Screens/wait_sms/wait_sms_screen.dart';
import 'package:turkeysh_smart_home/Views/Screens/wifi_auth/wifi_auth_screen.dart';
import 'package:turkeysh_smart_home/Widgets/showcase/my_show_case_widget.dart';
import '../Views/Screens/boards/board_list/boards_list_screen.dart';
import '../Views/Screens/devices/device_input/device_input_screen.dart';

class RouteHelper {
  static const String initial = '/';
  static const String localAuth = '/local-auth';
  static const String addNewRoom = '/add-new-room';
  static const String setting = '/setting';
  static const String gsmSetting = '/gsm-setting';
  static const String boardsList = '/boards-list';
  static const String boardInput = '/board-input';
  static const String deviceInput = '/device-input';
  static const String deviceList = '/device-list';
  static const String boardDetailList = '/board-detail-list';
  static const String gsmLogin = '/gsm-login';
  static const String splash = '/splash';
  static const String language = '/language';
  static const String signIn = '/sign-in';
  static const String signUp = '/sign-up';
  static const String main = '/main';
  static const String scenario = '/scenario-list';
  static const String conditionSensorList = '/sensor-condition-list';
  static const String scenarioInput = '/scenario-input';
  static const String conditionSensorInput = '/sensor-condition-input';
  static const String pinPutInput = '/pin-put';
  static const String waitSMSInput = '/wait-sms';
  static const String authWifi = '/auth-wifi';

  static String getInitialRoute() => initial;

  static String getLocalAuthenticationRoute({required String from}) =>
      '$localAuth?from=$from';

  static String getLanguageRoute(String page) => '$language?page=$page';

  static String getAddNewRoomRoute() => addNewRoom;

  static String getSettingRoute() => setting;

  static String getGSMSettingRoute() => gsmSetting;

  static String getBoardsListRoute() => boardsList;

  static String getBoardInputRoute() => boardInput;

  static String getDeviceInputRoute() => deviceInput;

  static String getDeviceListRoute() => deviceList;

  static String getBoardDetailListRoute() => boardDetailList;

  static String getGSMLoginInputRoute() => gsmLogin;

  static String getScenarioListRoute() => scenario;

  static String getScenarioInputRoute() => scenarioInput;

  static String getConditionSensorListRoute() => conditionSensorList;

  static String getConditionSensorInputRoute() => conditionSensorInput;

  static String getPinPutRoute() => pinPutInput;

  static String getWaitSMSRoute() => waitSMSInput;

  static String getWifiAuthRoute() => authWifi;
  static List<GetPage> routes = [
    GetPage(
        name: language,
        page: () =>
            ChooseLanguageScreen(fromMenu: Get.parameters['page'] == 'menu')),
    GetPage(
        name: initial,
        page: () => getRoute(MyShowCaseWidget(
            builder: (_) => const DashboardScreen(pageIndex: 0))),
        binding: DashboardBinding()),
    GetPage(
        name: addNewRoom,
        page: () => getRoute(const AddNewRoom()),
        binding: AddNewRoomBinding()),
    GetPage(
        name: setting,
        page: () => getRoute(const SettingScreen()),
        binding: SettingBiding()),
    GetPage(
        name: gsmSetting,
        page: () => getRoute(const GSMSettingScreen()),
        binding: GSMSettingBiding()),
    GetPage(
        name: boardsList,
        page: () => getRoute(const BoardsScreenList()),
        binding: BoardsListBinding()),
    GetPage(
        name: boardInput,
        page: () => getRoute(const BoardInputScreen()),
        binding: BoardInputBinding()),
    GetPage(
        name: deviceInput,
        page: () => getRoute(const DeviceInputScreen()),
        binding: DeviceInputBinding()),
    GetPage(
        name: deviceList,
        page: () => getRoute(const DeviceListScreen()),
        binding: DeviceListBinding()),
    GetPage(
        name: boardDetailList,
        page: () => getRoute(const BoardDetailListScreen()),
        binding: BoardDetailListBinding()),
    GetPage(
        name: localAuth,
        page: () => getRoute(LocalAuthScreen(from: Get.parameters['from']))),
    GetPage(
        name: scenario,
        page: () => getRoute(const ScenarioListScreen()),
        binding: ScenarioListBinding()),
    GetPage(
        name: scenarioInput,
        page: () => getRoute(const ScenarioInputScreen()),
        binding: ScenarioInputBinding()),
    GetPage(
        name: conditionSensorList,
        page: () => getRoute(const ConditionSetterListScreen()),
        binding: ConditionSetterListBinding()),
    GetPage(
        name: conditionSensorInput,
        page: () => getRoute(const ConditionSetterInputScreen()),
        binding: ConditionSetterInputBinding()),
    GetPage(
        name: pinPutInput,
        page: () => getRoute(const PinPutScreen()),
        binding: PinPutBinding()),
    GetPage(
        name: waitSMSInput,
        page: () => getRoute(const WaitSMSScreen()),
        binding: WaitSMSBinding()),
    GetPage(
        name: authWifi,
        page: () => getRoute(const WifiAuthScreen()),
        binding: WifiAuthBinding())
  ];

  static getRoute(Widget navigateTo) {
    return navigateTo;

    /// Update and Maintenance Application
    /*int _minimumVersion = 0;
    if (GetPlatform.isAndroid) {
      _minimumVersion =
          Get.find<SplashController>().configModel.appMinimumVersionAndroid;
    } else if (GetPlatform.isIOS) {
      _minimumVersion =
          Get.find<SplashController>().configModel.appMinimumVersionIos;
    }
    return AppConstants.appVersion < _minimumVersion
        ? UpdateScreen(isUpdate: true)
        : Get.find<SplashController>().configModel.maintenanceMode
            ? UpdateScreen(isUpdate: false)
            : Get.find<LocationController>().getUserAddress() != null
                ? navigateTo
                : AccessLocationScreen(
                    fromSignUp: false,
                    fromHome: false,
                    route: Get.currentRoute);*/
  }
}
