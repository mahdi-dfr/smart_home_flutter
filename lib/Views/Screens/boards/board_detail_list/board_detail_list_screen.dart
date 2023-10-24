import 'package:flutter/material.dart';
import 'package:flutter_sticky_header/flutter_sticky_header.dart';
import 'package:get/get.dart';
import 'package:turkeysh_smart_home/Controllers/board_detail_controller.dart';
import 'package:turkeysh_smart_home/Utils/app_tables_names.dart';
import 'package:turkeysh_smart_home/Utils/dimensions.dart';
import 'package:turkeysh_smart_home/Utils/styles.dart';
import 'package:turkeysh_smart_home/Widgets/custom_app_bar.dart';
import 'package:turkeysh_smart_home/Widgets/header_sticky.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/board_with_detail_device_kind.dart';

class BoardDetailListScreen extends StatelessWidget {
  const BoardDetailListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    BoardDetailsController boardDetailsController =
        Get.find<BoardDetailsController>();
    boardDetailsController.init();
    return SafeArea(
        child: Scaffold(
      backgroundColor: Get.theme.scaffoldBackgroundColor,
      appBar: CustomAppBar(
        height: Dimensions.defaultAppbarHeightSmall,
        titleWidget: Text('boards_full_detail_title'.tr,
            style: Styles.instance.getHeaderFont()),
      ),
      body: GetBuilder<BoardDetailsController>(
        builder: (controller) {
          return !controller.loading
              ? CustomScrollView(
                  scrollDirection: Axis.vertical,
                  slivers: getSlivers(controller.boardDetails),
                )
              : Container();
        },
      ),
    ));
  }

  List<SliverStickyHeader> getSlivers(
      BoardWithFullDetails boardWithFullDetails) {
    List<SliverStickyHeader> list = [];
    if (boardWithFullDetails.relay3Times != null) {
      list.add(SliverStickyHeader(
        header: HeaderSticky(titleText: AppTableNames.relay3TimesTbl.tr),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, i) => ListTile(
              leading: CircleAvatar(
                child: Text(
                    boardWithFullDetails.relay3Times![i].uniqueId.toString()),
              ),
              title: Text(boardWithFullDetails.relay3Times![i].name),
            ),
            childCount: boardWithFullDetails.relay3Times!.length,
          ),
        ),
      ));
    }
    if (boardWithFullDetails.relay1Times != null) {
      list.add(SliverStickyHeader(
        header: HeaderSticky(titleText: AppTableNames.relay1TimesTbl.tr),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, i) => ListTile(
              leading: CircleAvatar(
                child: Text(
                    boardWithFullDetails.relay1Times![i].uniqueId.toString()),
              ),
              title: Text(boardWithFullDetails.relay1Times![i].name),
            ),
            childCount: boardWithFullDetails.relay1Times!.length,
          ),
        ),
      ));
    }
    if (boardWithFullDetails.motionDetectors != null) {
      list.add(SliverStickyHeader(
        header: HeaderSticky(titleText: AppTableNames.motionDetectorTbl.tr),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, i) => ListTile(
              leading: CircleAvatar(
                child: Text(boardWithFullDetails.motionDetectors![i].uniqueId
                    .toString()),
              ),
              title: Text(boardWithFullDetails.motionDetectors![i].name!),
            ),
            childCount: boardWithFullDetails.motionDetectors!.length,
          ),
        ),
      ));
    }
    if (boardWithFullDetails.dimmers != null) {
      list.add(SliverStickyHeader(
        header: HeaderSticky(titleText: AppTableNames.dimmerTbl.tr),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, i) => ListTile(
              leading: CircleAvatar(
                child:
                    Text(boardWithFullDetails.dimmers![i].uniqueId.toString()),
              ),
              title: Text(boardWithFullDetails.dimmers![i].name!),
            ),
            childCount: boardWithFullDetails.dimmers!.length,
          ),
        ),
      ));
    }
    if (boardWithFullDetails.tempDetects != null) {
      list.add(SliverStickyHeader(
        header: HeaderSticky(titleText: AppTableNames.tempDetectorTbl.tr),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, i) => ListTile(
              leading: CircleAvatar(
                child: Text(
                    boardWithFullDetails.tempDetects![i].uniqueId.toString()),
              ),
              title: Text(boardWithFullDetails.tempDetects![i].name!),
            ),
            childCount: boardWithFullDetails.tempDetects!.length,
          ),
        ),
      ));
    }
    if (boardWithFullDetails.humidSensors != null) {
      list.add(SliverStickyHeader(
        header: HeaderSticky(titleText: AppTableNames.humidityDetectionTbl.tr),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, i) => ListTile(
              leading: CircleAvatar(
                child: Text(
                    boardWithFullDetails.humidSensors![i].uniqueId.toString()),
              ),
              title: Text(boardWithFullDetails.humidSensors![i].name!),
            ),
            childCount: boardWithFullDetails.humidSensors!.length,
          ),
        ),
      ));
    }
    if (boardWithFullDetails.gasSensors != null) {
      list.add(SliverStickyHeader(
        header: HeaderSticky(titleText: AppTableNames.gasDetectionTbl.tr),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, i) => ListTile(
              leading: CircleAvatar(
                child: Text(
                    boardWithFullDetails.gasSensors![i].uniqueId.toString()),
              ),
              title: Text(boardWithFullDetails.gasSensors![i].name!),
            ),
            childCount: boardWithFullDetails.gasSensors!.length,
          ),
        ),
      ));
    }
    if (boardWithFullDetails.soilSensors != null) {
      list.add(SliverStickyHeader(
        header: HeaderSticky(titleText: AppTableNames.soilDetectionTbl.tr),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, i) => ListTile(
              leading: CircleAvatar(
                child: Text(
                    boardWithFullDetails.soilSensors![i].uniqueId.toString()),
              ),
              title: Text(boardWithFullDetails.soilSensors![i].name!),
            ),
            childCount: boardWithFullDetails.soilSensors!.length,
          ),
        ),
      ));
    }
    if (boardWithFullDetails.tempSetters != null) {
      list.add(SliverStickyHeader(
        header: HeaderSticky(titleText: AppTableNames.sensorSetterTbl.tr),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, i) => ListTile(
              leading: CircleAvatar(
                child: Text(
                    boardWithFullDetails.tempSetters![i].uniqueId.toString()),
              ),
              title: Text(boardWithFullDetails.tempSetters![i].name!),
            ),
            childCount: boardWithFullDetails.tempSetters!.length,
          ),
        ),
      ));
    }
    return list;
  }
}
