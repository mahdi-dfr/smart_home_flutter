import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:turkeysh_smart_home/Controllers/boards_list_controller.dart';
import 'package:turkeysh_smart_home/Helpers/route_helper.dart';
import 'package:turkeysh_smart_home/Utils/dimensions.dart';
import 'package:turkeysh_smart_home/Utils/styles.dart';
import 'package:turkeysh_smart_home/Views/Screens/boards/widget/boards_popup.dart';
import 'package:turkeysh_smart_home/Widgets/custom_app_bar.dart';
import 'package:turkeysh_smart_home/Widgets/lottie_empty.dart';
class BoardsScreenList extends StatelessWidget {
  const BoardsScreenList({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: Get.theme.scaffoldBackgroundColor,
        appBar: CustomAppBar(
            height: Dimensions.defaultAppbarHeightSmall,
            titleWidget: Text(
              'boards_list_title'.tr,
              style: Styles.instance.getHeaderFont(),
            )),
        body: GetBuilder<BoardsListController>(
          init: BoardsListController(),
          builder: (c) {
            return c.boardsList.isEmpty
                ? Center(
              child: SizedBox(
                width: Get.width,
                height: Get.height / 3,
                child: const LottieEmpty(),
              ),
            )
                : ListView.builder(
                itemCount: c.boardsList.length,
                itemBuilder: (context, index) {
                  return /*SettingItemWidget(
                    title: c.boardsList[index].boardName,
                    leading: const Icon(Icons.developer_board_off_sharp),
                  )*/
                    BoardsPopUp(c.boardsList[index]);
                });
          },
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            Get.toNamed(RouteHelper.getBoardInputRoute(),
                arguments: {'id': '0'});
          },
          child: const Icon(
            Icons.add,
            color: Colors.white,
            size: Dimensions.iconSizeNormal,
          ),
        ),
      ),
    );
  }}