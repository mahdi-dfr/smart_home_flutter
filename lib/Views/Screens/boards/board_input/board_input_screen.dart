import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:turkeysh_smart_home/Controllers/board_input_controller.dart';
import 'package:turkeysh_smart_home/Utils/common_functions.dart';
import 'package:turkeysh_smart_home/Utils/dimensions.dart';
import 'package:turkeysh_smart_home/Utils/styles.dart';
import 'package:turkeysh_smart_home/Views/base/custom_snackbar.dart';
import 'package:turkeysh_smart_home/Widgets/custom_app_bar.dart';
import 'package:turkeysh_smart_home/Widgets/my_turkeysh_card.dart';
import 'package:turkeysh_smart_home/data/model/db_models/boards_model_entity.dart';

class BoardInputScreen extends StatelessWidget {
  const BoardInputScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    BoardInputController boardInputCL = Get.find<BoardInputController>();
    boardInputCL.init();
    return SafeArea(
        child: Scaffold(
            appBar: CustomAppBar(
              height: Dimensions.defaultAppbarHeightSmall,
              titleWidget: Text(
                'board_input'.tr,
                style: Styles.instance.getHeaderFont(),
              ),
            ),
            body: Column(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: GetBuilder<BoardInputController>(
                    init: BoardInputController(),
                    builder: (c) {
                      return SingleChildScrollView(
                          scrollDirection: Axis.vertical,
                          child: Column(
                            mainAxisSize: MainAxisSize.max,
                            children: [
                              CommonFunctions.myAppTextField(
                                  (p0) => c.edited = true,
                                  TextFieldType.NAME,
                                  'board_name'.tr,
                                  c.boardNameTC),
                              /*CommonFunctions().myAppTextField(
                                  (p0) => c.edited = true,
                                  TextFieldType.PHONE,
                                  'board_unique_id'.tr,
                                  c.boardUniqueIDTC),*/
                              ...c.boardTypes.map((e) {
                                return MyTurkeyshCard(
                                  myWidget: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      IgnorePointer(
                                        ignoring: c.boardId != 0,
                                        child: RadioListTile(
                                          value: e.id!,
                                          groupValue: c.boardTypeId,
                                          title: Text(e.boardTypeName!),
                                          onChanged: (value) {
                                            c.updateBoarderTypeId(
                                                int.parse(value.toString()));
                                          },
                                          activeColor: Get.theme.primaryColor,
                                        ),
                                      ),
                                      e.boardTypeInput != 0
                                          ? const SizedBox()
                                          : DropdownButtonFormField<int>(
                                              alignment: Alignment.center,
                                              isExpanded: true,
                                              hint: Text(
                                                'select_gsm_controller'.tr,
                                                style: Styles.instance
                                                    .getHeaderFont(),
                                              ),
                                              selectedItemBuilder:
                                                  (BuildContext context) {
                                                return c.gsmBoards.map<Widget>(
                                                    (BoardsModelEntity value) {
                                                  return Container(
                                                    alignment:
                                                        Alignment.centerRight,
                                                    child: Text(
                                                      value.boardName,
                                                      style: Styles.instance
                                                          .getHeaderFont(),
                                                    ),
                                                  );
                                                }).toList();
                                              },
                                              value: c.gsmInput,
                                              icon: const Icon(
                                                  Icons.arrow_downward),
                                              elevation: 16,
                                              style: TextStyle(
                                                  color: Get.theme.textTheme
                                                      .bodyText1!.color!),
                                              decoration: InputDecoration(
                                                  label: Text(
                                                      'gsm_input_board'.tr),
                                                  border:
                                                      const OutlineInputBorder()),
                                              onChanged: (int? newValue) {
                                                c.edited = true;
                                                if (c.gsmInput != newValue) {
                                                  c.gsmInput = newValue;
                                                }
                                              },
                                              items: c.gsmBoards.map<
                                                      DropdownMenuItem<int>>(
                                                  (BoardsModelEntity value) {
                                                return DropdownMenuItem<int>(
                                                  value: value.id,
                                                  child: ListTile(
                                                    title:
                                                        Text(value.boardName),
                                                    leading: CircleAvatar(
                                                      child: Text(
                                                        value.uniqueID
                                                            .toString(),
                                                        style: Styles.instance
                                                            .getHeaderFont(),
                                                      ), // no matter how big it is, it won't overflow
                                                    ),
                                                  ),
                                                );
                                              }).toList(),
                                            ).paddingAll(
                                              Dimensions.paddingSizeDefault),
                                      e.boardTypeInput != 0
                                          ? const SizedBox()
                                          : DropdownButtonFormField<int>(
                                              alignment: Alignment.center,
                                              isExpanded: true,
                                              hint: Text(
                                                'select_wifi_controller'.tr,
                                                style: Styles.instance
                                                    .getHeaderFont(),
                                              ),
                                              selectedItemBuilder:
                                                  (BuildContext context) {
                                                return c.wifiBoards.map<Widget>(
                                                    (BoardsModelEntity value) {
                                                  return Container(
                                                    alignment:
                                                        Alignment.centerRight,
                                                    child: Text(
                                                      value.boardName,
                                                      style: Styles.instance
                                                          .getHeaderFont(),
                                                    ),
                                                  );
                                                }).toList();
                                              },
                                              value: c.wifiInput,
                                              icon: const Icon(
                                                  Icons.arrow_downward),
                                              elevation: 16,
                                              style: TextStyle(
                                                  color: Get.theme.textTheme
                                                      .bodyText1!.color!),
                                              decoration: InputDecoration(
                                                  label: Text(
                                                      'wifi_input_board'.tr),
                                                  border:
                                                      const OutlineInputBorder()),
                                              onChanged: (int? newValue) {
                                                c.edited = true;
                                                if (c.wifiInput != newValue) {
                                                  c.wifiInput = newValue;
                                                }
                                              },
                                              items: c.wifiBoards.map<
                                                      DropdownMenuItem<int>>(
                                                  (BoardsModelEntity value) {
                                                return DropdownMenuItem<int>(
                                                  value: value.id,
                                                  child: ListTile(
                                                    title:
                                                        Text(value.boardName),
                                                    leading: CircleAvatar(
                                                      child: Text(
                                                        value.uniqueID
                                                            .toString(),
                                                        style: Styles.instance
                                                            .getHeaderFont(),
                                                      ), // no matter how big it is, it won't overflow
                                                    ),
                                                  ),
                                                );
                                              }).toList(),
                                            ).paddingAll(
                                              Dimensions.paddingSizeDefault),
                                      /*!AppConstants.sensorBoards
                                              .contains(e.boardTypeName)
                                          ? const SizedBox()
                                          : DropdownButtonFormField<int>(
                                              alignment: Alignment.center,
                                              isExpanded: true,
                                              hint: Text(
                                                'select_sensor_type'.tr,
                                                style: Styles.instance
                                                    .getHeaderFont(),
                                              ),
                                              selectedItemBuilder:
                                                  (BuildContext context) {
                                                return c.sensors.map<Widget>(
                                                    (SensorTypeModel value) {
                                                  return Container(
                                                    alignment:
                                                        Alignment.centerRight,
                                                    child: Text(
                                                      value.name!.tr,
                                                      style: Styles.instance
                                                          .getHeaderFont(),
                                                    ),
                                                  );
                                                }).toList();
                                              },
                                              value: c.sensorType,
                                              icon: const Icon(
                                                  Icons.arrow_downward),
                                              elevation: 16,
                                              style: TextStyle(
                                                  color: Get.theme.textTheme
                                                      .bodyText1!.color!),
                                              decoration: InputDecoration(
                                                  label: Text('sensor_type'.tr),
                                                  border:
                                                      const OutlineInputBorder()),
                                              onChanged: (int? newValue) {
                                                if (c.sensorType != newValue) {
                                                  c.sensorType = newValue;
                                                  c.edited = true;
                                                }
                                              },
                                              items: c.sensors
                                                  .map<DropdownMenuItem<int>>(
                                                      (SensorTypeModel value) {
                                                return DropdownMenuItem<int>(
                                                  value: value.id,
                                                  child: ListTile(
                                                    title: Text(value.name!.tr),
                                                    leading: CircleAvatar(
                                                      child: Text(
                                                        value.id.toString(),
                                                        style: Styles.instance
                                                            .getHeaderFont(),
                                                      ), // no matter how big it is, it won't overflow
                                                    ),
                                                  ),
                                                );
                                              }).toList(),
                                            ).paddingAll(
                                              Dimensions.paddingSizeDefault),*/
                                    ],
                                  ),
                                );
                              }).toList(),
                            ],
                          ));
                    },
                  ),
                ),
                AppButton(
                  color: Get.theme.primaryColor,
                  textStyle: Get.theme.textTheme.button,
                  // Optional
                  width: Get.width,
                  text: "submit".tr,
                  onTap: () {
                    if (boardInputCL.checkInputs()) {
                      boardInputCL.insertOrEditBoard().then((value) {
                        debugPrint('value:' + value.toString());
                        Get.back();
                        showCustomSnackBar(
                            value
                                ? boardInputCL.boardId == 0
                                    ? 'success_board_insert'.tr
                                    : 'success_board_update'.tr
                                : boardInputCL.boardId == 0
                                    ? 'failed_board_insert'.tr
                                    : 'failed_board_update'.tr,
                            isError: !value);
                      });
                    } else {
                      showCustomSnackBar('required_field_necessary'.tr,
                          isError: true);
                    }
                  },
                ).paddingSymmetric(
                    horizontal: Dimensions.paddingSizeDefault,
                    vertical: Dimensions.paddingSizeDefault),
              ],
            )));
  }
}
