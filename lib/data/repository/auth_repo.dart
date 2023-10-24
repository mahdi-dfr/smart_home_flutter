import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:turkeysh_smart_home/Utils/app_constants.dart';
import 'package:turkeysh_smart_home/data/api/api_client.dart';
import 'package:turkeysh_smart_home/data/model/body/signup_body.dart';

class AuthRepo {
  final ApiClient apiClient;
  final SharedPreferences sharedPreferences;

  AuthRepo({required this.apiClient, required this.sharedPreferences});

  Future<Response> registration(SignUpBody signUpBody) async {
    return await apiClient.postData(
        AppConstants.REGISTER_URI, signUpBody.toJson());
  }

  Future<Response> login(
      {required String email, required String password}) async {
    return await apiClient.postData(
        AppConstants.LOGIN_URI, {"email": email, "password": password});
  }

  Future<Response> updateToken() async {
    String deviceToken10 = 'Hi dear';
    if (GetPlatform.isIOS) {
      /*NotificationSettings settings =
          await FirebaseMessaging.instance.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );
      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        deviceToken10 = await _saveDeviceToken();
      }*/
    } else {
      deviceToken10 = await _saveDeviceToken();
    }
    if (!GetPlatform.isWeb) {
      ///Firebase//FirebaseMessaging.instance.subscribeToTopic(AppConstants.TOPIC);
    }
    return await apiClient.postData(AppConstants.TOKEN_URI,
        {"_method": "put", "cm_firebase_token": deviceToken10});
  }

  Future<String> _saveDeviceToken() async {
    String deviceToken10 = 'Hi Dear';
    if (!GetPlatform.isWeb) {
      if (GetPlatform.isIOS) {
        ///firebase//deviceToken10 = (await FirebaseMessaging.instance.getAPNSToken()) ?? '';
      } else {
        ///firebase//deviceToken10 = (await FirebaseMessaging.instance.getToken()) ?? '';
      }
    }
    if (kDebugMode) {
      print('--------Device Token---------- $deviceToken10');
    }
    return deviceToken10;
  }

  Future<Response> forgetPassword(String email) async {
    return await apiClient
        .postData(AppConstants.FORGET_PASSWORD_URI, {"email": email});
  }

  Future<Response> verifyToken(String token) async {
    return await apiClient
        .getData('${AppConstants.VERIFY_EMAIL_TOKEN_URI}/$token');
  }

  Future<Response> resetPassword(
      {required String resetToken,
      required String email,
      required String password}) async {
    return await apiClient.postData(
      AppConstants.RESET_PASSWORD_URI,
      {
        "_method": "put",
        "email_token": resetToken,
        "email": email,
        "password": password
      },
    );
    // for  user token
  }

  Future<bool> saveUserToken(String token) async {
    debugPrint('token:$token');
    apiClient.token = token;
    apiClient.updateHeader(token);
    return await sharedPreferences.setString(AppConstants.TOKEN, token);
  }

  String getUserToken() {
    return sharedPreferences.getString(AppConstants.TOKEN) ?? "";
  }

  bool isLoggedIn() {
    return sharedPreferences.containsKey(AppConstants.TOKEN);
  }

  bool clearSharedData() {
    /*if (!GetPlatform.isWeb) {
      FirebaseMessaging.instance.unsubscribeFromTopic(AppConstants.TOPIC);
    }*/
    sharedPreferences.remove(AppConstants.TOKEN);
    apiClient.token = null;
    apiClient.updateHeader(null);
    return true;
  }

  bool isNotificationActive() {
    return sharedPreferences.getBool(AppConstants.NOTIFICATION) ?? true;
  }

  void setNotificationActive(bool isActive) {
    if (isActive) {
      updateToken();
    } else {
      if (!GetPlatform.isWeb) {
        FirebaseMessaging.instance.unsubscribeFromTopic(AppConstants.TOPIC);
        if (isLoggedIn()) {
          FirebaseMessaging.instance.unsubscribeFromTopic(AppConstants.TOPIC);
        }
      }
    }
    sharedPreferences.setBool(AppConstants.NOTIFICATION, isActive);
  }

  Future<Response> resendEmailToken(String email) async {
    return await apiClient
        .postData(AppConstants.RESEND_EMAIL_TOKEN, {'email': email});
  }

  Future<Response> logout() async {
    return await apiClient.postData(AppConstants.LOGOUT_URI, {});
  }
}
