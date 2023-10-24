import 'package:expandable/expandable.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:turkeysh_smart_home/Helpers/sms_helper_repo.dart';
import 'package:turkeysh_smart_home/Utils/dimensions.dart';
import 'package:turkeysh_smart_home/Utils/styles.dart';
import 'package:turkeysh_smart_home/Widgets/my_turkeysh_card.dart';
import 'package:turkeysh_smart_home/data/model/db_models/scenario_model_entity.dart';

class ScenariosPopUp extends StatelessWidget {
  const ScenariosPopUp(this.popup, {Key? key}) : super(key: key);
  final ScenarioModelEntity popup;

  Widget _buildTiles(ScenarioModelEntity root) {
    //ScenarioListController scenarioListCT = Get.find<ScenarioListController>();
    return ExpandableNotifier(
      // <-- Provides ExpandableController to its children
      child: Column(
        children: [
          Expandable(
            // <-- Driven by ExpandableController from ExpandableNotifier
            collapsed: MyTurkeyshCard(
              myWidget: ExpandableButton(
                  // <-- Expands when tapped on the cover photo
                  child: getMainWidget(root)),
            ),
            expanded: MyTurkeyshCard(
              imageHeight: 300,
              imageWidth: 300,
              imageLeft: -120,
              imageRight: -120,
              myWidget: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ExpandableButton(
                      // <-- Expands when tapped on the cover photo
                      child: getMainWidget(root)),
                  const Divider(
                    height: 1,
                    thickness: 1,
                  ),
                  Wrap(
                    alignment: WrapAlignment.spaceAround,
                    direction: Axis.horizontal,
                    runSpacing: 20,
                    spacing: 10,
                    children: <Widget>[
                      SizedBox(
                        width: (Get.width - 70) / 3,
                        child: TextButton(
                          onPressed: () async {
                            //TODO Scenario Detail View
                            await SMSHelperRepo.instance
                                .getAllDataFromScenario(root.id!);
                            /*Get.toNamed(RouteHelper.getBoardDetailListRoute(),
                                arguments: {
                                  'id': root.boardsModelEntity.id.toString()
                                });*/
                          },
                          child: Column(
                            children: <Widget>[
                              const Icon(Icons.list),
                              const Padding(
                                padding: EdgeInsets.symmetric(
                                    vertical: Dimensions.paddingSizeExtraSmall),
                              ),
                              Text(
                                'view_scenario'.tr,
                                textAlign: TextAlign.center,
                                style: Styles.instance.getHeaderFont(),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(
                        width: (Get.width - 70) / 3,
                        child: TextButton(
                          onPressed: () {
                            showConfirmDialogCustom(Get.context!,
                                cancelable: false,
                                positiveText: 'edit'.tr,
                                negativeText: 'cancel'.tr,
                                onAccept: (context) {
                                  Navigator.pop(context);
                                  // TODO Edit Scenario
                                  /*Get.toNamed(RouteHelper.getBoardInputRoute(),
                                      arguments: {
                                        "id":
                                            root.boardsModelEntity.id.toString()
                                      });*/
                                },
                                title: 'edit_confirmation_question_text'.tr,
                                dialogType: DialogType.UPDATE,
                                onCancel: (context) {
                                  Navigator.pop(context);
                                });
                          },
                          child: Column(
                            children: <Widget>[
                              const Icon(Icons.edit),
                              const Padding(
                                padding: EdgeInsets.symmetric(
                                    vertical: Dimensions.paddingSizeExtraSmall),
                              ),
                              Text(
                                'edit_scenario'.tr,
                                textAlign: TextAlign.center,
                                style: Styles.instance.getHeaderFont(),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(
                        width: (Get.width - 70) / 3,
                        child: TextButton(
                          onPressed: () {
                            showConfirmDialogCustom(Get.context!,
                                positiveText: 'delete'.tr,
                                negativeText: 'cancel'.tr,
                                onAccept: (context) async {
                              /*List<DeviceModelEntity> devices =
                                  await boardListCT.getActiveDevicesOfBoard(
                                      root.boardsModelEntity.id!);
                              if (kDebugMode) {
                                print(devices.toString());
                              }
                              if (devices.isEmpty) {
                                bool result = await boardListCT
                                    .deleteBoardById(root.boardsModelEntity.id);
                                if (result) {
                                  showCustomSnackBar('delete_board_success'.tr,
                                      isError: !result);
                                } else {
                                  showCustomSnackBar('delete_board_failed'.tr,
                                      isError: !result);
                                }
                              } else {
                                showCustomSnackBar(
                                    'board_has_devices_delete_failed'.tr,
                                    isError: true);
                              }*/
                              //TODO Scenario Delete
                            },
                                title: 'delete_confirmation_question_text'.tr,
                                dialogType: DialogType.DELETE);
                          },
                          child: Column(
                            children: <Widget>[
                              const Icon(Icons.delete),
                              const Padding(
                                padding: EdgeInsets.symmetric(
                                    vertical: Dimensions.paddingSizeExtraSmall),
                              ),
                              Text(
                                'delete_scenario'.tr,
                                textAlign: TextAlign.center,
                                style: Styles.instance.getHeaderFont(),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(
                        width: (Get.width - 70) / 3,
                        child: TextButton(
                          onPressed: () {
                            //Todo Active Scenario
                          },
                          child: Column(
                            children: <Widget>[
                              const Icon(Icons.sim_card),
                              const Padding(
                                padding: EdgeInsets.symmetric(
                                    vertical: Dimensions.paddingSizeExtraSmall),
                              ),
                              Text(
                                'active_scenario'.tr,
                                textAlign: TextAlign.center,
                                style: Styles.instance.getHeaderFont(),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _buildTiles(popup);
  }

  Widget getMainWidget(ScenarioModelEntity root) {
    return ListTile(
      title: Text(
        root.scenarioName,
        style: Styles.instance.getHeaderFont(),
      ),
      /*subtitle: Text(
        root.,
        style: Styles.instance.getHeaderFont(),
      ),*/
      leading: CircleAvatar(
        child: Text(
          root.id.toString(),
          style: Styles.instance.getHeaderFont().copyWith(color: Colors.white),
        ),
        backgroundColor: Get.theme.primaryColor,
      ),
    );
  }
}
