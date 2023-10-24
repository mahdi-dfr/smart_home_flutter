import 'package:get/get.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';
import 'package:local_auth_ios/local_auth_ios.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:turkeysh_smart_home/Utils/app_constants.dart';

class LocalAuthController extends GetxController {
  bool _activeFingerPrint = false;

  bool get activeFingerPrint => _activeFingerPrint;
  final SharedPreferences sharedPreferences;

  LocalAuthController({required this.sharedPreferences}) {
    _loadCurrentFingerState();
  }

  static Future<bool> isBiometricSupported() async {
    LocalAuthentication localAuthentication = LocalAuthentication();
    return await localAuthentication.isDeviceSupported();
  }

  static Future<bool> canCheckBiometrics() async {
    LocalAuthentication localAuthentication = LocalAuthentication();
    return localAuthentication.canCheckBiometrics;
  }

  static Future<bool> authenticateWithBiometrics() async {
    LocalAuthentication localAuthentication = LocalAuthentication();
    bool isAuthenticated = false;
    if ((await isBiometricSupported()) && (await canCheckBiometrics())) {
      isAuthenticated = await localAuthentication.authenticate(
          localizedReason: 'complete_biometrics_to_proceed'.tr,
          authMessages: <AuthMessages>[
            AndroidAuthMessages(
              signInTitle: 'auth_required'.tr,
              cancelButton: 'no_thanks'.tr,
            ),
            IOSAuthMessages(
              cancelButton: 'no_thanks'.tr,
            ),
          ],
          options: const AuthenticationOptions(
            stickyAuth: true,
          ));
    }
    return isAuthenticated;
  }

  void toggleFingerPrint() async {
    _activeFingerPrint = !_activeFingerPrint;
    sharedPreferences.setBool(AppConstants.fingerPrint, _activeFingerPrint);
    update();
  }

  void _loadCurrentFingerState() async {
    _activeFingerPrint =
        sharedPreferences.getBool(AppConstants.fingerPrint) ?? false;
    update();
  }
}
