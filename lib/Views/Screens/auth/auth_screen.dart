import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:turkeysh_smart_home/Controllers/local_auth_controller.dart';
import 'package:turkeysh_smart_home/Helpers/route_helper.dart';
import 'package:turkeysh_smart_home/Utils/dimensions.dart';
import 'package:turkeysh_smart_home/Utils/images.dart';
import 'package:turkeysh_smart_home/Utils/styles.dart';

class LocalAuthScreen extends StatelessWidget {
  final String? from;

  const LocalAuthScreen({Key? key, this.from}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        backgroundColor: Get.theme.backgroundColor,
        body: Column(
          children: [
            Expanded(
                flex: 2,
                child: Center(
                    child: Lottie.asset(Images.lottieFingerPrint2,
                        fit: BoxFit.fitWidth))),
            Text(
              'please_tap_below_to_authorize'.tr,
              style: Styles.instance.getHeaderFont(),
            ),
            Expanded(
              flex: 1,
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    Expanded(
                      child: AppButton(
                        color: Get.theme.primaryColor,
                        textStyle: Get.theme.textTheme.button, // Optional
                        onTap: () async {
                          if ((await LocalAuthController
                                  .isBiometricSupported()) &&
                              (await LocalAuthController
                                  .canCheckBiometrics())) {
                            LocalAuthController.authenticateWithBiometrics()
                                .then((value) {
                              if (value) {
                                if (from == 'start') {
                                  Get.offAndToNamed(
                                      RouteHelper.getInitialRoute());
                                } else {
                                  Get.back();
                                }
                              }
                            });
                          } else {
                            if (from == 'start') {
                              Get.offAndToNamed(RouteHelper.getInitialRoute());
                            } else {
                              Get.back();
                            }
                          }
                        },
                        text: 'authenticate'.tr,
                      ).paddingSymmetric(
                          horizontal: Dimensions.paddingSizeDefault),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
