import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:turkeysh_smart_home/Controllers/scenario_list_controller.dart';
import 'package:turkeysh_smart_home/Helpers/route_helper.dart';
import 'package:turkeysh_smart_home/Utils/dimensions.dart';
import 'package:turkeysh_smart_home/Utils/styles.dart';
import 'package:turkeysh_smart_home/Views/Screens/scenario/widget/scenarios_popup.dart';
import 'package:turkeysh_smart_home/Widgets/custom_app_bar.dart';
import 'package:turkeysh_smart_home/Widgets/lottie_empty.dart';

class ScenarioListScreen extends StatelessWidget {
  const ScenarioListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: CustomAppBar(
            height: Dimensions.defaultAppbarHeightSmall,
            titleWidget: Text(
              'scenario_list_title'.tr,
              style: Styles.instance.getHeaderFont(),
            )),
        body: GetBuilder<ScenarioListController>(
          init: ScenarioListController(),
          builder: (c) {
            return c.scenarioList.isEmpty
                ? Center(
                    child: SizedBox(
                      width: Get.width,
                      height: Get.height / 3,
                      child: const LottieEmpty(),
                    ),
                  )
                : ListView.builder(
                    itemCount: c.scenarioList.length,
                    itemBuilder: (context, index) {
                      return /*SettingItemWidget(
                    title: c.boardsList[index].boardName,
                    leading: const Icon(Icons.developer_board_off_sharp),
                  )*/
                          ScenariosPopUp(c.scenarioList[index]);
                    });
          },
        ),
        floatingActionButton: FloatingActionButton(
          heroTag: 'addScenario',
          onPressed: () {
            Get.toNamed(RouteHelper.getScenarioInputRoute(),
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
  }
}
