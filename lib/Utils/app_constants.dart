import 'package:turkeysh_smart_home/Utils/app_tables_names.dart';
import 'package:turkeysh_smart_home/Utils/images.dart';
import 'package:turkeysh_smart_home/data/model/response/language_model.dart';

class AppConstants {
  static const List<String> wwekDays = [
    'saturday',
    'sunday',
    'monday',
    'tuesday',
    'wednesday',
    'thursday',
    'friday'
  ];
  static const String mainAppName = 'Turkey Smart Home';
  static const String baseUrl = 'https://turkeysh.com';
  static const String theme = 'themeKey';
  static const String introTourKey = 'introTourKey';
  static const String autoSendSMSKey = 'autoSendSMSKey';
  static const String languageCode = 'LANGUAGE_CODE';
  static const String countryCode = 'COUNTRY_CODE';
  static const String fingerPrint = 'fingerPrintKey';
  static const String pattern = 'patternUseKey';
  static const String token = 'turkeyshToken';
  static const List<String> gsmBoardsName = ['TSH-2022'];
  static const List<String> sensorBoards = ['Sensor'];
  static const List<String> sensorDeviceKinds = [
    AppTableNames.gasDetectionTbl,
    AppTableNames.soilDetectionTbl,
    AppTableNames.tempDetectorTbl,
    AppTableNames.humidityDetectionTbl
  ];
  static const List<String> wifiBoardsName = ['TSH-8022'];
  static const List<String> aggregateFunctions = ['ave', 'sum', 'max', 'min'];
  static const List<String> onOffDeviceType = [
    AppTableNames.dimmerTbl,
    AppTableNames.relay3TimesTbl,
    AppTableNames.relay1TimesTbl,
    AppTableNames.motionDetectorTbl,
  ];
  static List<LanguageModel> languages = [
    LanguageModel(
        imageUrl: Images.persian,
        languageName: 'persian',
        countryCode: 'IR',
        languageCode: 'fa'),
    LanguageModel(
        imageUrl: Images.english,
        languageName: 'English',
        countryCode: 'US',
        languageCode: 'en'),
    /*LanguageModel(
        imageUrl: Images.arabic,
        languageName: '
        countryCode: 'SA',
        languageCode: 'ar'),*/
  ];
  static const int appVersion = 1;
  static const String appBaseUrl = 'http://turkeysh.com';
  static String defaultGSMPassword = '*1234*';
  static String defaultIRCountryISOCode = 'IR';
  static String defaultIRCountryCode = '98';
  static const String REGISTER_URI = '/api/register';
  static const String LOGIN_URI = '/api/login';
  static const String TOPIC = 'all_zone_customer';
  static const String TOKEN_URI = '/api/update-cm-firebase-token';
  static const String FORGET_PASSWORD_URI = '/api/forgot';
  static const String VERIFY_EMAIL_TOKEN_URI = '/api/verify-email-token';
  static const String RESET_PASSWORD_URI = '/api/reset-password';
  static const String CHECK_EMAIL_URI = '/api/check-email';
  static const String TOKEN = 'USER_TOKEN';
  static const String NOTIFICATION = 'notification';
  static const String LOGOUT_URI = '/api/logout';
  static const String RESEND_EMAIL_TOKEN = '/api/resend-email-token';
}
