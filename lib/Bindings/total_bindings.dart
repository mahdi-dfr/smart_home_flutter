import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:turkeysh_smart_home/Controllers/add_new_room_controller.dart';
import 'package:turkeysh_smart_home/Controllers/board_detail_controller.dart';
import 'package:turkeysh_smart_home/Controllers/board_input_controller.dart';
import 'package:turkeysh_smart_home/Controllers/boards_list_controller.dart';
import 'package:turkeysh_smart_home/Controllers/condition_setter_input_controller.dart';
import 'package:turkeysh_smart_home/Controllers/condition_setter_list_controller.dart';
import 'package:turkeysh_smart_home/Controllers/device_input_controller.dart';
import 'package:turkeysh_smart_home/Controllers/device_list_controller.dart';
import 'package:turkeysh_smart_home/Controllers/gsm_setting_controller.dart';
import 'package:turkeysh_smart_home/Controllers/home_controller.dart';
import 'package:turkeysh_smart_home/Controllers/pin_put_controller.dart';
import 'package:turkeysh_smart_home/Controllers/scenario_input_controller.dart';
import 'package:turkeysh_smart_home/Controllers/scenario_list_controller.dart';
import 'package:turkeysh_smart_home/Controllers/setting_controller.dart';
import 'package:turkeysh_smart_home/Controllers/wait_sms_controller.dart';
import 'package:turkeysh_smart_home/Controllers/wifi_auth_controller.dart';
import 'package:turkeysh_smart_home/Utils/app_constants.dart';
import 'package:turkeysh_smart_home/data/api/api_client.dart';
import 'package:turkeysh_smart_home/data/repository/auth_repo.dart';

class DashboardBinding implements Bindings {
  @override
  void dependencies() {
    // TODO: implement dependencies
    Get.lazyPut<HomeController>(() => HomeController());
  }
}

class AddNewRoomBinding implements Bindings {
  @override
  void dependencies() {
    // TODO: implement dependencies
    Get.lazyPut<AddNewRoomController>(() => AddNewRoomController());
  }
}

class SettingBiding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SettingController>(
            () => SettingController(sharedPreferences: Get.find()));
  }
}

class GSMSettingBiding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<GSMSettingController>(() => GSMSettingController());
  }
}

class BoardsListBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<BoardsListController>(() => BoardsListController());
  }
}

class BoardInputBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<BoardInputController>(() => BoardInputController());
  }
}

class DeviceInputBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DeviceInputController>(() => DeviceInputController());
  }
}

class DeviceListBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DeviceListController>(() => DeviceListController());
  }
}

class BoardDetailListBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<BoardDetailsController>(() => BoardDetailsController());
  }
}

class ScenarioListBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ScenarioListController>(() => ScenarioListController());
  }
}

class ScenarioInputBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ScenarioInputController>(() => ScenarioInputController());
  }
}

class ConditionSetterListBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ConditionSetterListController>(
            () => ConditionSetterListController());
  }
}

class ConditionSetterInputBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ConditionSetterInputController>(
            () => ConditionSetterInputController());
  }
}

class PinPutBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PinPutController>(() => PinPutController());
  }
}

class WaitSMSBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<WaitSMSController>(() => WaitSMSController());
  }
}

class WifiAuthBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ApiClient>(()=>ApiClient(appBaseUrl: AppConstants.baseUrl, sharedPreferences: Get.find<SharedPreferences>()));
    Get.lazyPut<AuthRepo>(() =>
        AuthRepo(
            apiClient: Get.find<ApiClient>(),
            sharedPreferences: Get.find<SharedPreferences>()));
    Get.lazyPut<WifiAuthController>(
            () => WifiAuthController(authRepo: Get.find<AuthRepo>()));
  }
}