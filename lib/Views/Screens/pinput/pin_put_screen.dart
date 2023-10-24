import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:pinput/pinput.dart';
import 'package:turkeysh_smart_home/Controllers/pin_put_controller.dart';
import 'package:turkeysh_smart_home/Utils/dimensions.dart';
import 'package:turkeysh_smart_home/Utils/images.dart';
import 'package:turkeysh_smart_home/Utils/styles.dart';
import 'package:turkeysh_smart_home/Views/base/custom_snackbar.dart';

class PinPutScreen extends StatelessWidget {
  const PinPutScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final defaultPinTheme = PinTheme(
      width: 56,
      height: 56,
      textStyle: TextStyle(
          fontSize: 20,
          color: Get.theme.primaryColor,
          fontWeight: FontWeight.w600),
      decoration: BoxDecoration(
        border: Border.all(color: Get.theme.primaryColor.withOpacity(0.5)),
        borderRadius: BorderRadius.circular(8),
      ),
    );
    final focusedPinTheme = defaultPinTheme.copyWith(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        color: Get.theme.primaryColor.withOpacity(0.2),
        border: Border.all(color: Get.theme.primaryColor),
        borderRadius: BorderRadius.circular(8),
      ),
    );
    final submittedPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration!.copyWith(color: Colors.white),
    );
    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        body: GetBuilder<PinPutController>(builder: (logic) {
          return Column(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(
                height: 80,
              ),
              Text(
                'otp_verification'.tr,
                style:
                    Styles.instance.getTopHeaderFont().copyWith(fontSize: 30),
              ).paddingSymmetric(
                  vertical: Dimensions.paddingSizeDefault,
                  horizontal: Dimensions.paddingSizeDefault),
              Directionality(
                textDirection: TextDirection.ltr,
                /*PinFieldAutoFill(
                  controller: logic.pinTC,
                  keyboardType: TextInputType.number,
                  autoFocus: true,
                  codeLength: 6,
                  onCodeSubmitted: (code) {
                    debugPrint(code);
                  },
                  onCodeChanged: (code) {
                    logic.pinTC.text = code.toString();
                    if (code!.length == 6) {
                      FocusScope.of(context).requestFocus(FocusNode());
                      if (code == logic.pinCode) {
                        Get.back(result: true);
                      } else {
                        debugPrint('error in pin input'.tr);
                        showCustomSnackBar('pinput error'.tr);
                      }
                    }
                    logic.update();
                  },
                  currentCode: logic.pinTC.text,
                  decoration: UnderlineDecoration(
                    textStyle: Styles.instance.getHeaderFont().copyWith(
                        color: Get.theme.primaryColor,
                        fontSize: 20,
                        fontWeight: FontWeight.w600),
                    colorBuilder:
                        FixedColorBuilder(Colors.black.withOpacity(0.3)),
                  ),
                )*/
                child: Pinput(
                  onChanged: (pin) {
                    //debugPrint(pin);
                    logic.update();
                  },
                  cursor: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(
                            bottom: Dimensions.paddingSizeSmall),
                        width: 22,
                        height: 1,
                        color: Get.theme.primaryColor,
                      ),
                    ],
                  ),
                  controller: logic.pinTC,
                  onClipboardFound: (value) {
                    /*if (value.length == 6) {
                      logic.pinTC.text = value;
                    }*/
                  },
                  autofocus: true,
                  keyboardType: TextInputType.number,
                  length: 6,
                  onSubmitted: (pin) {
                    if (pin == logic.pinCode) {
                      Get.back(result: true);
                      showCustomSnackBar('pin_code_received_successfully'.tr,
                          isError: false);
                    } else {
                      //debugPrint('error in pin input'.tr);
                      showCustomSnackBar('pinput_error'.tr);
                    }
                  },
                  defaultPinTheme: defaultPinTheme,
                  focusedPinTheme: focusedPinTheme,
                  submittedPinTheme: submittedPinTheme,
                  validator: (s) {
                    return s == logic.pinCode ? null : 'pin_incorrect'.tr;
                  },
                  pinputAutovalidateMode: PinputAutovalidateMode.onSubmit,
                  androidSmsAutofillMethod:
                      AndroidSmsAutofillMethod.smsRetrieverApi,
                  //smsCodeMatcher: '[0-9]*',
                  //enableSuggestions: true,
                  showCursor: true,
                  onCompleted: (pin) {
                    if (pin == logic.pinCode) {
                      Get.back(result: true);
                      showCustomSnackBar('pin_code_received_successfully'.tr,
                          isError: false);
                    } else {
                      //debugPrint('error in pin input'.tr);
                      showCustomSnackBar('pinput error'.tr);
                    }
                  },
                ).paddingSymmetric(horizontal: Dimensions.paddingSizeDefault),
              ),
              Expanded(
                child: Lottie.asset(
                  Images.lottieHome2,
                  fit: BoxFit.fitWidth,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.max,
                children: [
                  Expanded(
                      child: Text(
                    'desc_wait_to_respond_your_changes_from_board'.tr,
                    style: Styles.instance.getHeaderFont(),
                  ).paddingSymmetric(horizontal: Dimensions.paddingSizeDefault))
                ],
              ),
              AppButton(
                color: Get.theme.primaryColor,
                textStyle: Get.theme.textTheme.button,
                // Optional
                width: Get.width,
                text: "resend_sms".tr,
                onTap: () async {
                  logic.resendSMS();
                },
              ).paddingSymmetric(
                  horizontal: Dimensions.paddingSizeDefault,
                  vertical: Dimensions.paddingSizeDefault)
            ],
          );
        }),
      ),
    );
  }
}
