import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:math' as math;
import 'package:nb_utils/nb_utils.dart';
import 'package:turkeysh_smart_home/Controllers/localization_controller.dart';
import 'package:turkeysh_smart_home/Helpers/route_helper.dart';
import 'package:turkeysh_smart_home/Utils/images.dart';
import 'package:turkeysh_smart_home/Widgets/drawer_item_list.dart';
import 'package:turkeysh_smart_home/Widgets/oval_right_border_clipper.dart';

class MyDrawerWidget extends StatelessWidget {
  final GlobalKey<ScaffoldState> scaffoldKey;

  const MyDrawerWidget({Key? key, required this.scaffoldKey}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    LocalizationController controller = Get.find();
    return ClipPath(
      clipper: OvalRightBorderClipper(),
      clipBehavior: Clip.antiAliasWithSaveLayer,
      child: Drawer(
        child: Container(
          padding: const EdgeInsets.only(left: 16.0),
          decoration: BoxDecoration(
            color: Get.theme.bottomAppBarColor,
          ),
          width: 300,
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.max,
              children: <Widget>[
                Container(
                  alignment: controller.isLtr
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 40, vertical: 8),
                  child: IconButton(
                    icon: Icon(
                      Icons.power_settings_new,
                      color: Get.theme.primaryColor,
                    ),
                    onPressed: () {
                      scaffoldKey.currentState!.openEndDrawer();
                    },
                  ),
                ),
                Container(
                  height: 90,
                  width: 90,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    //shape: BoxShape.circle,
                    //border: Border.all(width: 2, color: Colors.orange),
                    image: DecorationImage(image: AssetImage(Images.logo)),
                  ),
                ),
                const SizedBox(height: 5.0),
                Expanded(
                  child: Stack(
                    children: [
                      Positioned(
                        left: controller.isLtr ? null : 0,
                        right: controller.isLtr ? 0 : null,
                        bottom: 00,
                        child: Transform(
                          alignment: Alignment.center,
                          transform:
                              Matrix4.rotationY(controller.isLtr ? math.pi : 0),
                          child: Container(
                            height: 500,
                            width: 500,
                            decoration: BoxDecoration(
                              image: DecorationImage(
                                  image: AssetImage(Get.isDarkMode
                                      ? Images.logoDark
                                      : Images.logo),
                                  fit: BoxFit.cover,
                                  opacity: 0.05),
                            ),
                          ),
                        ),
                      ),
                      SingleChildScrollView(
                        scrollDirection: Axis.vertical,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Divider(),
                            15.height,
                            drawerItemList(
                                icon: const Icon(Icons.language),
                                title: "language".tr,
                                scaffoldKey: scaffoldKey,
                                onTap: () {
                                  Get.toNamed(
                                      RouteHelper.getLanguageRoute('menu'));
                                }),
                            15.height,
                            const Divider(),
                            15.height,
                            drawerItemList(
                                icon: const Icon(Icons.settings),
                                title: "setting".tr,
                                scaffoldKey: scaffoldKey,
                                onTap: () {
                                  Get.toNamed(RouteHelper.getSettingRoute());
                                }),
                            15.height,
                            const Divider(),
                            15.height,
                            drawerItemList(
                                icon: const Icon(Icons.developer_board),
                                title: "boards_setting".tr,
                                scaffoldKey: scaffoldKey,
                                onTap: () {
                                  Get.toNamed(RouteHelper.getBoardsListRoute());
                                }),
                            15.height,
                            const Divider(),
                            15.height,
                            drawerItemList(
                                icon: const Icon(Icons.info),
                                title: "about_us".tr,
                                scaffoldKey: scaffoldKey,
                                onTap: () {
                                  //Todo Page about us...
                                }),
                            15.height,
                            const Divider(),
                            15.height,
                            drawerItemList(
                                icon: const Icon(Icons.shopping_bag),
                                title: "store".tr,
                                scaffoldKey: scaffoldKey,
                                onTap: () {
                                  //Todo Page store WebView
                                }),
                            15.height,
                            const Divider()
                          ],
                        ),
                      ).paddingSymmetric(horizontal: 40),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
