import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:turkeysh_smart_home/Controllers/condition_setter_list_controller.dart';
import 'package:turkeysh_smart_home/Helpers/route_helper.dart';
import 'package:turkeysh_smart_home/Utils/dimensions.dart';
import 'package:turkeysh_smart_home/Utils/styles.dart';
import 'package:turkeysh_smart_home/Widgets/custom_app_bar.dart';
import 'package:turkeysh_smart_home/Widgets/device/custom_widget_sensor_setter.dart';
import 'package:turkeysh_smart_home/Widgets/lottie_empty.dart';

class ConditionSetterListScreen extends StatelessWidget {
  const ConditionSetterListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: GetBuilder<ConditionSetterListController>(
          init: ConditionSetterListController(),
          builder: (c) {
            return Scaffold(
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              appBar: CustomAppBar(
                  height: Dimensions.defaultAppbarHeightSmall,
                  titleWidget: Text(
                    'condition_setter_list_title'.tr,
                    style: Styles.instance.getHeaderFont(),
                  )),
              body: c.setterList.isEmpty
                  ? Center(
                      child: SizedBox(
                        width: Get.width,
                        height: Get.height / 3,
                        child: const LottieEmpty(),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(bottom: 56),
                      itemCount: c.setterList.length,
                      itemBuilder: (context, index) {
                        return /*SettingItemWidget(
                    title: c.boardsList[index].boardName,
                    leading: const Icon(Icons.developer_board_off_sharp),
                  )*/
                            SensorSetterWidget(
                          controller: c,
                          sensorSetter: c.setterList[index],
                        );
                      }),
              floatingActionButton: c.setterList.isEmpty
                  ? FloatingActionButton(
                      heroTag: 'addSensorSetter',
                      onPressed: () {
                        Get.toNamed(RouteHelper.getConditionSensorInputRoute(),
                            arguments: {'id': '0'});
                      },
                      child: const Icon(
                        Icons.add,
                        color: Colors.white,
                        size: Dimensions.iconSizeNormal,
                      ),
                    )
                  : null,
            );
          }),
    );
  }
}
