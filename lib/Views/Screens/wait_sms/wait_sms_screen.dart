import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:turkeysh_smart_home/Controllers/wait_sms_controller.dart';
import 'package:turkeysh_smart_home/Utils/common_functions.dart';
import 'package:turkeysh_smart_home/Utils/dimensions.dart';
import 'package:turkeysh_smart_home/Utils/images.dart';
import 'package:turkeysh_smart_home/Utils/styles.dart';
import 'package:turkeysh_smart_home/Views/base/custom_snackbar.dart';

class WaitSMSScreen extends StatelessWidget {
  const WaitSMSScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<WaitSMSController>(
      builder: (logic) {
        return WillPopScope(
          onWillPop: () async {
            if (logic.canExit) {
              return true;
            } else {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text('back_press_again_to_confirm_exit'.tr,
                    style: Styles.instance
                        .getHeaderFont()
                        .copyWith(color: Colors.white)),
                behavior: SnackBarBehavior.floating,
                backgroundColor: Get.theme.primaryColor,
                duration: const Duration(seconds: 2),
                margin: const EdgeInsets.all(Dimensions.paddingSizeSmall),
              ));
              logic.canExit = true;
              Timer(const Duration(seconds: 2), () {
                logic.canExit = false;
              });
              return false;
            }
          },
          child: Scaffold(
            body: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                    child: SingleChildScrollView(
                  child: Column(
                    children: [
                      const SizedBox(
                        height: 80,
                      ),
                      Text(
                        'wait_for_sms'.tr,
                        style: Styles.instance
                            .getTopHeaderFont()
                            .copyWith(fontSize: 30),
                      ).paddingSymmetric(
                          vertical: Dimensions.paddingSizeDefault,
                          horizontal: Dimensions.paddingSizeDefault),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: CircularProgressIndicator(
                          color: Get.theme.primaryColor,
                        ).paddingSymmetric(
                            horizontal: Dimensions.paddingSizeDefault),
                      ).paddingAll(Dimensions.paddingSizeDefault),
                      Text('sms_received:'.tr),
                      Text(logic.smsContent),
                      Visibility(
                        visible: logic.smsContentManually,
                        child: CommonFunctions.myAppTextField(
                            (p0) => null,
                            TextFieldType.NAME,
                            'sms_content_manually',
                            logic.smsContentTC,
                            focusNode: logic.smsContentFN,
                            maxLines: 3,
                            minLines: 1,
                            suffix: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                    onPressed: () async {
                                      ClipboardData? cdata =
                                          await Clipboard.getData(
                                              Clipboard.kTextPlain);
                                      logic.smsContentTC.text +=
                                          cdata?.text ?? '';
                                    },
                                    icon: const Icon(Icons.paste)),
                                IconButton(
                                    onPressed: () {
                                      logic.smsContent =
                                          logic.smsContentTC.text;
                                      logic.smsContentManually = false;
                                      logic.update();
                                    },
                                    icon: const Icon(Icons.check)),
                              ],
                            )),
                      ),
                      AppButton(
                        enabled: !logic.smsContentManually,
                        color: Get.theme.primaryColor,
                        textStyle: Get.theme.textTheme.button,
                        // Optional
                        width: Get.width,
                        text: "enter_sms_content_manually".tr,
                        onTap: () {
                          logic.smsContentTC.text = logic.smsContent;
                          logic.smsContentManually = true;
                          logic.smsContentFN.requestFocus();
                          logic.update();
                        },
                      ).paddingSymmetric(
                          horizontal: Dimensions.paddingSizeDefault,
                          vertical: Dimensions.paddingSizeDefault),
                      Lottie.asset(
                        Images.lottieHome2,
                        width: Get.width,
                        height: Get.height / 3,
                        fit: BoxFit.contain,
                      ),
                    ],
                  ),
                )),
                Row(
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    Expanded(
                        child: Text(
                      'desc_wait_to_respond_your_changes_from_board'.tr,
                      style: Styles.instance.getHeaderFont(),
                    ).paddingSymmetric(
                            horizontal: Dimensions.paddingSizeDefault))
                  ],
                ),
                AppButton(
                  color: Get.theme.primaryColor,
                  textStyle: Get.theme.textTheme.button,
                  // Optional
                  width: Get.width,
                  text: "resend_sms".tr,
                  onTap: () async {
                    await logic.resendSMS();
                  },
                ).paddingSymmetric(
                    horizontal: Dimensions.paddingSizeDefault,
                    vertical: Dimensions.paddingSizeDefault),
                AppButton(
                  enabled: logic.smsContent != '' && !logic.smsContentManually,
                  color: Get.theme.primaryColor,
                  textStyle: Get.theme.textTheme.button,
                  // Optional
                  width: Get.width,
                  text: "import_sms".tr,
                  onTap: () async {
                    //debugPrint('1111111');
                    await logic.importSMS();
                  },
                ).paddingSymmetric(
                    horizontal: Dimensions.paddingSizeDefault,
                    vertical: Dimensions.paddingSizeDefault)
              ],
            ),
          ),
        );
      },
    );
  }
}
