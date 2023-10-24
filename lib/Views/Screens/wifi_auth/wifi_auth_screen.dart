import 'package:flutter/material.dart';
import 'package:flutter_login/flutter_login.dart';
import 'package:get/get.dart';
import 'package:turkeysh_smart_home/Controllers/wifi_auth_controller.dart';
import 'package:turkeysh_smart_home/Utils/dimensions.dart';
import 'package:turkeysh_smart_home/Utils/images.dart';
import 'package:turkeysh_smart_home/Widgets/custom_app_bar.dart';

class WifiAuthScreen extends StatelessWidget {
  const WifiAuthScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<WifiAuthController>(builder: (logic) {
      return Scaffold(
        appBar: CustomAppBar(
          backgroundColor: Get.theme.primaryColor,
          height: Dimensions.defaultAppbarHeightExtraSmall,
          //titleWidget: Text(''.tr),
        ),
        body: logic.isLoggedIn()
            ? Container(
                color: Colors.blue,
                child: Center(
                  child: IconButton(
                    icon: const Icon(Icons.logout),
                    onPressed: () {
                      logic.logout();
                    },
                  ),
                ),
              )
            : FlutterLogin(
                logo: Images.logoDark,
                loginAfterSignUp: false,
                onSignup: logic.registration,
                messages: LoginMessages(
                    loginButton: 'login'.tr,
                    confirmRecoverIntro: 'confirm.recover.intro'.tr,
                    additionalSignUpFormDescription:
                        'signup.additional.desc'.tr,
                    signupButton: 'signup'.tr,
                    goBackButton: 'back'.tr,
                    signUpSuccess: 'signup.success'.tr,
                    additionalSignUpSubmitButton: 'submit'.tr,
                    confirmSignupButton: 'confirm.signup'.tr,
                    passwordHint: 'password.hint'.tr,
                    confirmPasswordHint: 'password.confirm.hint'.tr,
                    recoverCodePasswordDescription: 'password.recover.desc'.tr,
                    recoverPasswordIntro: 'password.recover.intro'.tr,
                    recoverPasswordDescription: 'password.recover.desc'.tr,
                    recoverPasswordButton: 'password.recover.button'.tr,
                    recoveryCodeHint: 'recover.code.hint'.tr,
                    recoverPasswordSuccess: 'password.recover.success'.tr,
                    flushbarTitleSuccess: 'success_message'.tr,
                    confirmationCodeHint: 'confirm.code.hint'.tr,
                    confirmSignupSuccess: 'signup.confirm.success'.tr,
                    flushbarTitleError: 'error_message'.tr,
                    userHint: 'user.hint'.tr,
                    forgotPasswordButton: 'password.forgot'.tr,
                    resendCodeButton: 'resend.code.button'.tr,
                    resendCodeSuccess: 'resend.code.success'.tr,
                    confirmSignupIntro: 'confirm.signup.intro'.tr,
                    setPasswordButton: 'password.setButton'.tr,
                    confirmationCodeValidationError:
                        'confirm.code.valid.error'.tr,
                    confirmPasswordError: 'confirm.password.error'.tr,
                    confirmRecoverSuccess: 'confirm.recover.success'.tr,
                    recoveryCodeValidationError: 'recover.valid.error'.tr),
                onConfirmSignup: logic.confirmSignup,
                onResendCode: logic.resendSignUpCode,
                passwordValidator: logic.passwordValidation,
                userValidator: logic.userValidation,
                additionalSignupFields: [
                  UserFormField(
                      keyName: 'name',
                      icon: const Icon(Icons.person),
                      displayName: 'name'.tr,
                      userType: LoginUserType.name),
                  UserFormField(
                    keyName: 'phone',
                    icon: const Icon(Icons.mobile_friendly),
                    displayName: 'phone'.tr,
                  ),
                  UserFormField(
                    keyName: 'address',
                    icon: const Icon(Icons.pin_drop),
                    displayName: 'address'.tr,
                  ),
                ],
                onLogin: logic.login,
                logoTag: 'TURKEYSH'.tr,
                title: 'TURKEYSH'.tr,
                navigateBackAfterRecovery: true,
                onConfirmRecover: logic.onConfirmRecover,
                onRecoverPassword: logic.onForgotPassword,
              ),
      );
    });
  }
}
