import 'package:flutter/material.dart';
import 'package:flutter_login/flutter_login.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:turkeysh_smart_home/data/model/body/signup_body.dart';
import 'package:turkeysh_smart_home/data/model/response/response_model.dart';
import 'package:turkeysh_smart_home/data/repository/auth_repo.dart';

class WifiAuthController extends GetxController {
  final AuthRepo authRepo;

  WifiAuthController({required this.authRepo}) {
    _notification = authRepo.isNotificationActive();
  }

  bool _isLoading = false;
  bool _notification = true;
  bool _acceptTerms = true;

  bool get isLoading => _isLoading;

  bool get notification => _notification;

  bool get acceptTerms => _acceptTerms;

  Future<String?> registration(SignupData signUpData) async {
    _isLoading = true;
    SignUpBody signUpBody = SignUpBody(
      email: signUpData.name,
      password: signUpData.password,
      passwordConfirm: signUpData.password,
      name: signUpData.additionalSignupData!['name'],
      address: signUpData.additionalSignupData!['address'],
      phone: signUpData.additionalSignupData!['phone'],
      type: 2,
    );
////debugPrint('signUpBody: ${signUpBody.toJson().toString()}');
    update();
    Response response = await authRepo.registration(signUpBody);
    ResponseModel responseModel;
    if (response.statusCode == 200) {
/*if (!Get.find<SplashController>().configModel.customerVerification) {
        authRepo.saveUserToken(response.body["token"]);
        await authRepo.updateToken();
      }*/
//debugPrint('response: ${response.body["message"]}');
//authRepo.saveUserToken(response.body["token"]);
//await authRepo.updateToken();
      responseModel = ResponseModel(true, response.body["message"]);
    } else {
      responseModel = ResponseModel(false, response.statusText ?? '');
    }
    _isLoading = false;
    update();

    return responseModel.isSuccess ? null : responseModel.message;
  }

  Future<void> logout() async {
    _isLoading = true;
////debugPrint('signUpBody: ${signUpBody.toJson().toString()}');
    update();
    Response response = await authRepo.logout();
    if (response.statusCode == 200) {
/*if (!Get.find<SplashController>().configModel.customerVerification) {
        authRepo.saveUserToken(response.body["token"]);
        await authRepo.updateToken();
      }*/
//debugPrint('response: ${response.body["message"]}');
      clearSharedData();
    } else {}
    _isLoading = false;
    update();
    Get.back();
  }

  Future<String?> login(LoginData loginData) async {
    update();
    String email = loginData.name;
    String password = loginData.password;
    Response response = await authRepo.login(email: email, password: password);
//debugPrint(response.toString());
    ResponseModel responseModel;
    if (response.statusCode == 200) {
      await authRepo.saveUserToken(response.body['token']);
//await authRepo.updateToken();
      responseModel = ResponseModel(true, '${response.body['token']}');
    } else {
      responseModel = ResponseModel(false, response.body['error'] ?? '');
    }
    update();
    return responseModel.isSuccess ? null : responseModel.message;
  }

  Future<void> updateToken() async {
    await authRepo.updateToken();
  }

  String _verificationCode = '';

  String get verificationCode => _verificationCode;

  void updateVerificationCode(String query) {
    _verificationCode = query;
    update();
  }

  bool _isActiveRememberMe = false;

  bool get isActiveRememberMe => _isActiveRememberMe;

  void toggleTerms() {
    _acceptTerms = !_acceptTerms;
    update();
  }

  void toggleRememberMe() {
    _isActiveRememberMe = !_isActiveRememberMe;
    update();
  }

  bool isLoggedIn() {
    return authRepo.isLoggedIn();
  }

  bool clearSharedData() {
    return authRepo.clearSharedData();
  }

  String getUserToken() {
    return authRepo.getUserToken();
  }

  bool setNotificationActive(bool isActive) {
    _notification = isActive;
    authRepo.setNotificationActive(isActive);
    update();
    return _notification;
  }

  Future<String?>? confirmSignup(String p1, LoginData p2) async {
    _isLoading = true;
    update();
//debugPrint('p1:$p1');
    Response response = await authRepo.verifyToken(p1);
//debugPrint('response:$response');
    ResponseModel responseModel;
//debugPrint('status:${response.statusCode}');
    if (response.statusCode == 200) {
      responseModel = ResponseModel(true, response.body["message"]);
    } else {
      responseModel = ResponseModel(false, response.body['error'] ?? '');
//debugPrint('error:${response.body['error']}');
    }
    _isLoading = false;
    update();
    return responseModel.isSuccess ? null : responseModel.message;
  }

  Future<String?>? resendSignUpCode(SignupData p1) async {
////debugPrint('name:${p1.name ?? ''}');
    Response response = await authRepo.resendEmailToken(p1.name!);
////debugPrint('response:$response');
    ResponseModel responseModel;
////debugPrint('status:${response.statusCode}');
    if (response.statusCode == 200) {
      responseModel = ResponseModel(true, response.body["message"]);
    } else {
      responseModel = ResponseModel(false, response.body['error'] ?? '');
//debugPrint('error:${response.body['error']}');
    }
    update();
    return responseModel.isSuccess ? null : responseModel.message;
  }

  Future<String?>? onConfirmRecover(String p1, LoginData p2) async {
//debugPrint('name:${p2.toString() ?? ''}');
    Response response = await authRepo.resetPassword(
        resetToken: p1, email: p2.name, password: p2.password);
//debugPrint('response:$response');
    ResponseModel responseModel;
//debugPrint('status:${response.statusCode}');
    if (response.statusCode == 200) {
      responseModel = ResponseModel(true, response.body["message"]);
    } else {
      responseModel = ResponseModel(false, response.body['error'] ?? '');
//debugPrint('error:${response.body['error']}');
    }
    update();
    return responseModel.isSuccess ? null : responseModel.message;
  }

  Future<String?>? onForgotPassword(String p1) async {
////debugPrint('email:${p1 ?? ''}');
    Response response = await authRepo.forgetPassword(p1);
////debugPrint('response:$response');
    ResponseModel responseModel;
////debugPrint('status:${response.statusCode}');
    if (response.statusCode == 200) {
      responseModel = ResponseModel(true, response.body["message"]);
    } else {
      responseModel = ResponseModel(false, response.body['error'] ?? '');
////debugPrint('error:${response.body['error']}');
    }
    update();
    return responseModel.isSuccess ? null : responseModel.message;
  }

  String? passwordValidation(String? value) {
    debugPrint('pass:$value');
    if (value == null || value == '') {
      return 'password.short'.tr;
    }
    return null;
  }

  String? userValidation(String? value) {
    if (value.validateEmail()) {
      return null;
    } else {
      return 'email.valid.error'.tr;
    }
  }
}
