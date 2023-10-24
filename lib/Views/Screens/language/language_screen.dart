import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:turkeysh_smart_home/Controllers/localization_controller.dart';
import 'package:turkeysh_smart_home/Helpers/responsive_helper.dart';
import 'package:turkeysh_smart_home/Utils/app_constants.dart';
import 'package:turkeysh_smart_home/Utils/dimensions.dart';
import 'package:turkeysh_smart_home/Utils/images.dart';
import 'package:turkeysh_smart_home/Utils/styles.dart';
import 'package:turkeysh_smart_home/Views/Screens/language/widget/language_widget.dart';
import 'package:turkeysh_smart_home/Views/base/custom_snackbar.dart';
import 'package:turkeysh_smart_home/Widgets/custom_app_bar.dart';

class ChooseLanguageScreen extends StatelessWidget {
  final bool fromMenu;

  const ChooseLanguageScreen({Key? key, this.fromMenu = true})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        height: Dimensions.defaultAppbarHeightSmall,
        titleWidget: Text('language'.tr),
      ),
      body: SafeArea(
        child: GetBuilder<LocalizationController>(
            builder: (localizationController) {
          return Column(children: [
            Expanded(
                child: Center(
              child: Scrollbar(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                  child: Center(
                      child: SizedBox(
                    width: Dimensions.webMaxWidth,
                    child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(child: Image.asset(Images.logo, width: 100)),
                          const SizedBox(height: Dimensions.paddingSizeSmall),
                          //Center(child: Text(AppConstants.APP_NAME, style: robotoMedium.copyWith(fontSize: Dimensions.FONT_SIZE_LARGE))),
                          const SizedBox(height: 30),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: Dimensions.paddingSizeExtraSmall),
                            child: Text('select_language'.tr),
                          ),
                          const SizedBox(
                              height: Dimensions.paddingSizeExtraSmall),
                          GridView.builder(
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount:
                                  ResponsiveHelper.isDesktop(context)
                                      ? 4
                                      : ResponsiveHelper.isTab(context)
                                          ? 3
                                          : 2,
                              childAspectRatio: (1 / 1),
                            ),
                            itemCount: localizationController.languages.length,
                            physics: const NeverScrollableScrollPhysics(),
                            shrinkWrap: true,
                            itemBuilder: (context, index) => LanguageWidget(
                              languageModel:
                                  localizationController.languages[index],
                              localizationController: localizationController,
                              index: index,
                            ),
                          ),
                          const SizedBox(height: Dimensions.paddingSizeLarge),
                          Text('you_can_change_language'.tr,
                              style: Styles.instance.getHeaderFont().copyWith(
                                    fontSize: Dimensions.fontSizeSmall,
                                    color: Theme.of(context).disabledColor,
                                  )),
                        ]),
                  )),
                ),
              ),
            )),
            AppButton(
              width: Get.width,
              text: "submit".tr,
              textStyle: Get.theme.textTheme.button,
              color: Get.theme.primaryColor,
              margin: const EdgeInsets.all(Dimensions.paddingSizeSmall),
              onTap: () {
                if (localizationController.languages.isNotEmpty &&
                    localizationController.selectedIndex != -1) {
                  localizationController.setLanguage(Locale(
                    AppConstants.languages[localizationController.selectedIndex]
                        .languageCode,
                    AppConstants.languages[localizationController.selectedIndex]
                        .countryCode,
                  ));
                  if (fromMenu) {
                    Navigator.pop(context);
                  } else {
                    // Get.offNamed(RouteHelper.getOnBoardingRoute());
                  }
                } else {
                  showCustomSnackBar('select_a_language'.tr);
                }
              },
            ),
          ]);
        }),
      ),
    );
  }
}
