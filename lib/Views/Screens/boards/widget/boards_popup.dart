import 'dart:convert';
import 'package:expandable/expandable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:turkeysh_smart_home/Controllers/boards_list_controller.dart';
import 'package:turkeysh_smart_home/Helpers/room_helper_repo.dart';
import 'package:turkeysh_smart_home/Helpers/route_helper.dart';
import 'package:turkeysh_smart_home/Helpers/sms_helper_repo.dart';
import 'package:turkeysh_smart_home/Utils/dimensions.dart';
import 'package:turkeysh_smart_home/Utils/sms_functions.dart';
import 'package:turkeysh_smart_home/Utils/styles.dart';
import 'package:turkeysh_smart_home/Views/Screens/boards/board_list/sms_login_bottom_sheet.dart';
import 'package:turkeysh_smart_home/Views/base/custom_snackbar.dart';
import 'package:turkeysh_smart_home/Widgets/my_turkeysh_card.dart';
import 'package:turkeysh_smart_home/data/model/body/phone_number.dart';
import 'package:turkeysh_smart_home/data/model/db_models/board_with_board_type.dart';
import 'package:turkeysh_smart_home/data/model/db_models/device_entity.dart';

class BoardsPopUp extends StatelessWidget {
  const BoardsPopUp(this.popup, {Key? key}) : super(key: key);
  final BoardWithBoardType popup;

  Widget _buildTiles(BoardWithBoardType root) {
    BoardsListController boardListCT = Get.find<BoardsListController>();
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
                  Visibility(
                    visible: root.boardTypeEntity!.boardTypeInput == 0 ||
                        (root.boardTypeEntity!.boardTypeInput != 0 &&
                            boardListCT.gsmIds
                                .contains(root.boardsModelEntity.boardType)),
                    child: Row(
                      mainAxisSize: MainAxisSize.max,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                            child: ElevatedButton.icon(
                          icon: const Icon(Icons.email),
                          label: Text(
                            'update_board_status_gsm'.tr,
                            style: Styles.instance.getNormalFont(),
                          ),
                          onPressed: () async {
                            PermissionStatus? sendSMSPermissionStatus =
                                await Permission.sms.status;
                            if (sendSMSPermissionStatus !=
                                PermissionStatus.granted) {
                              if (await Permission.speech.isPermanentlyDenied) {
                                // The user opted to never again see the permission request dialog for this
                                // app. The only way to change the permission's status now is to let the
                                // user manually enable it in the system settings.
                                openAppSettings();
                              } else {
                                PermissionStatus permissionStatus =
                                    await Permission.sms.request();
                                sendSMSPermissionStatus = permissionStatus;
                                if (sendSMSPermissionStatus ==
                                    PermissionStatus.granted) {
                                  String result = '';
                                  switch (
                                      root.boardTypeEntity!.boardTypeName!) {
                                    case 'TSH-6012':
                                      {
                                        result = await SMSFunctions.instance
                                            .readRelay1TimeBoard(
                                                boardsModelEntity:
                                                    root.boardsModelEntity);
                                      }
                                      break;
                                    case 'Sensors':
                                      {
                                        result = await SMSFunctions.instance
                                            .readAllSensorsOfSensorBoard(
                                                boardsModelEntity:
                                                    root.boardsModelEntity);
                                      }
                                      break;
                                    case 'Dimmer':
                                      {
                                        debugPrint('dimmer select...');
                                        result = await SMSFunctions.instance
                                            .readDimmerBoard(
                                                boardsModelEntity:
                                                    root.boardsModelEntity);
                                      }
                                      break;
                                    case 'TSH-2022':
                                      {
                                        result = await SMSFunctions.instance
                                            .readAllConfigurationOfGsmBoard(
                                                boardsModelEntity:
                                                    root.boardsModelEntity);
                                      }
                                      break;
                                    case 'TSH-8022':
                                      {}
                                      break;
                                  }
                                  if (result != '') {
                                    String check = await Get.toNamed(
                                        RouteHelper.getWaitSMSRoute(),
                                        arguments: {'pin_code': result});
                                    if (check == '') {
                                      showCustomSnackBar(
                                          'do_not_answer_callback'.tr,
                                          isError: true);
                                    } else {
                                      //Todo update tables and others
                                    }
                                  }
                                } else {
                                  showCustomSnackBar(
                                      'app_does_not_allow_to_send_sms'.tr);
                                }
                              }
                            } else {
                              String result = '';
                              switch (root.boardTypeEntity!.boardTypeName!) {
                                case 'TSH-6012':
                                  {
                                    result = await SMSFunctions.instance
                                        .readRelay1TimeBoard(
                                            boardsModelEntity:
                                                root.boardsModelEntity);
                                  }
                                  break;
                                case 'Sensors':
                                  {
                                    result = await SMSFunctions.instance
                                        .readAllSensorsOfSensorBoard(
                                            boardsModelEntity:
                                                root.boardsModelEntity);
                                  }
                                  break;
                                case 'Dimmer':
                                  {
                                    debugPrint('dimmer select...');
                                    result = await SMSFunctions.instance
                                        .readDimmerBoard(
                                            boardsModelEntity:
                                                root.boardsModelEntity);
                                  }
                                  break;
                                case 'TSH-2022':
                                  {
                                    result = await SMSFunctions.instance
                                        .readAllConfigurationOfGsmBoard(
                                            boardsModelEntity:
                                                root.boardsModelEntity);
                                  }
                                  break;
                                case 'TSH-8022':
                                  {}
                                  break;
                              }
                              if (result != '') {
                                String check = await Get.toNamed(
                                    RouteHelper.getWaitSMSRoute(),
                                    arguments: {'pin_code': result});
                                if (check == '') {
                                  showCustomSnackBar(
                                      'do_not_answer_callback'.tr,
                                      isError: true);
                                } else {
                                  //Todo update tables and others
                                }
                              }
                            }
                          },
                        ).paddingSymmetric(horizontal: 3, vertical: 6)),
                        Expanded(
                            child: ElevatedButton.icon(
                          icon: const Icon(Icons.wifi),
                          label: Text(
                            'update_board_status_wifi'.tr,
                            style: Styles.instance.getNormalFont(),
                          ),
                          onPressed: () {
                            //Todo update board status wifi
                          },
                        ).paddingSymmetric(horizontal: 3, vertical: 6)),
                      ],
                    ),
                  ),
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
                      Visibility(
                        visible: (!boardListCT.wifiIds
                            .contains(root.boardsModelEntity.boardType)),
                        child: SizedBox(
                          width: (Get.width - 70) / 3,
                          child: TextButton(
                            onPressed: () {
                              Get.toNamed(RouteHelper.getBoardDetailListRoute(),
                                  arguments: {
                                    'id': root.boardsModelEntity.id.toString()
                                  });
                            },
                            child: Column(
                              children: <Widget>[
                                const Icon(Icons.list),
                                const Padding(
                                  padding: EdgeInsets.symmetric(
                                      vertical:
                                          Dimensions.paddingSizeExtraSmall),
                                ),
                                Text(
                                  'view_nodes'.tr,
                                  textAlign: TextAlign.center,
                                  style: Styles.instance.getHeaderFont(),
                                ),
                              ],
                            ),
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
                                  Get.toNamed(RouteHelper.getBoardInputRoute(),
                                      arguments: {
                                        "id":
                                            root.boardsModelEntity.id.toString()
                                      });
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
                                'edit_board'.tr,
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
                              List<DeviceModelEntity> devices =
                                  await boardListCT.getActiveDevicesOfBoard(
                                      root.boardsModelEntity.id!);
                              if (kDebugMode) {
                                print(devices.toString());
                              }
                              if (devices.isEmpty) {
                                if (await RoomHelperRepo.instance
                                    .isGsmBoardUsed(
                                        gsmBoardId:
                                            root.boardsModelEntity.id!)) {
                                  showCustomSnackBar(
                                      'board_is_controller_of_other_board'.tr,
                                      isError: true);
                                } else {
                                  bool result =
                                      await boardListCT.deleteBoardById(
                                          root.boardsModelEntity.id!);
                                  if (result) {
                                    showCustomSnackBar(
                                        'delete_board_success'.tr,
                                        isError: !result);
                                  } else {
                                    showCustomSnackBar('delete_board_failed'.tr,
                                        isError: !result);
                                  }
                                }
                              } else {
                                showCustomSnackBar(
                                    'board_has_devices_delete_failed'.tr,
                                    isError: true);
                              }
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
                                'delete_board'.tr,
                                textAlign: TextAlign.center,
                                style: Styles.instance.getHeaderFont(),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Visibility(
                        visible: (boardListCT.gsmIds
                                .contains(root.boardsModelEntity.boardType) ||
                            boardListCT.wifiIds
                                .contains(root.boardsModelEntity.boardType)),
                        child: SizedBox(
                          width: (Get.width - 70) / 3,
                          child: TextButton(
                            onPressed: () {
                              if (boardListCT.gsmIds
                                  .contains(root.boardsModelEntity.boardType)) {
                                Get.toNamed(RouteHelper.getGSMSettingRoute(),
                                    arguments: {
                                      'board_id':
                                          root.boardsModelEntity.id.toString()
                                    });
                              } else if (boardListCT.wifiIds
                                  .contains(root.boardsModelEntity.boardType)) {
                                Get.toNamed(
                                  RouteHelper.getWifiAuthRoute(),
                                );
                              }
                            },
                            child: Column(
                              children: <Widget>[
                                const Icon(Icons.settings),
                                const Padding(
                                  padding: EdgeInsets.symmetric(
                                      vertical:
                                          Dimensions.paddingSizeExtraSmall),
                                ),
                                Text(
                                  'settings'.tr,
                                  textAlign: TextAlign.center,
                                  style: Styles.instance.getHeaderFont(),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Visibility(
                        visible: (boardListCT.gsmIds
                            .contains(root.boardsModelEntity.boardType)),
                        child: SizedBox(
                          width: (Get.width - 70) / 3,
                          child: TextButton(
                            onPressed: () async {
                              boardListCT.smsLoginEntity =
                                  (await boardListCT.getActiveSMSLogin(
                                      root.boardsModelEntity.id!))!;
                              boardListCT.phoneNumber = MyPhoneNumber.fromJson(
                                  jsonDecode(
                                      boardListCT.smsLoginEntity.number!));
                              Get.bottomSheet(SMSLoginBottomSheet(
                                controller: boardListCT,
                              ));
                            },
                            child: Column(
                              children: <Widget>[
                                const Icon(Icons.sim_card),
                                const Padding(
                                  padding: EdgeInsets.symmetric(
                                      vertical:
                                          Dimensions.paddingSizeExtraSmall),
                                ),
                                Text(
                                  'set_number'.tr,
                                  textAlign: TextAlign.center,
                                  style: Styles.instance.getHeaderFont(),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Visibility(
                        visible: (boardListCT.gsmIds
                            .contains(root.boardsModelEntity.boardType)),
                        child: SizedBox(
                          width: (Get.width - 70) / 3,
                          child: TextButton(
                            onPressed: () async {
                              //SMSHelperRepo.instance.updateContactNull();
                              boardListCT.openContactBottomSheet(
                                  root.boardsModelEntity.id!);
                            },
                            child: Column(
                              children: <Widget>[
                                const Icon(Icons.contact_phone),
                                const Padding(
                                  padding: EdgeInsets.symmetric(
                                      vertical:
                                          Dimensions.paddingSizeExtraSmall),
                                ),
                                Text(
                                  'set_contacts'.tr,
                                  textAlign: TextAlign.center,
                                  style: Styles.instance.getHeaderFont(),
                                ),
                              ],
                            ),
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

  Widget getMainWidget(BoardWithBoardType root) {
    return ListTile(
      title: Text(
        root.boardsModelEntity.boardName,
        style: Styles.instance.getHeaderFont(),
      ),
      subtitle: Text(
        root.boardTypeEntity!.boardTypeName!,
        style: Styles.instance.getHeaderFont(),
      ),
      leading: CircleAvatar(
        backgroundColor: Get.theme.primaryColor,
        child: Text(
          root.boardsModelEntity.uniqueID.toString(),
          style: Styles.instance.getHeaderFont().copyWith(color: Colors.white),
        ),
      ),
    );
  }
}
