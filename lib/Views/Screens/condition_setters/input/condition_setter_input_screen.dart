import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:turkeysh_smart_home/Controllers/condition_setter_input_controller.dart';
import 'package:turkeysh_smart_home/Controllers/condition_setter_list_controller.dart';
import 'package:turkeysh_smart_home/Utils/app_constants.dart';
import 'package:turkeysh_smart_home/Utils/common_functions.dart';
import 'package:turkeysh_smart_home/Utils/dimensions.dart';
import 'package:turkeysh_smart_home/Utils/styles.dart';
import 'package:turkeysh_smart_home/Views/base/custom_snackbar.dart';
import 'package:turkeysh_smart_home/Widgets/custom_app_bar.dart';
import 'package:turkeysh_smart_home/data/model/db_models/boards_model_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/sensor_type_entity.dart';

class ConditionSetterInputScreen extends StatelessWidget {
  const ConditionSetterInputScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: Get.theme.backgroundColor,
        appBar: CustomAppBar(
            height: Dimensions.defaultAppbarHeightSmall,
            titleWidget: Text(
              'condition_setter_input_title'.tr,
              style: Styles.instance.getHeaderFont(),
            )),
        body: GetBuilder<ConditionSetterInputController>(
          init: ConditionSetterInputController(),
          builder: (c) {
            return Column(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                    child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      CommonFunctions.myAppTextField(
                          (p0) {},
                          TextFieldType.NAME,
                          'condition_name'.tr,
                          c.conditionNameTC,
                          focusNode: c.conditionNameFN),
                      DropdownButtonFormField<int>(
                        focusNode: c.inputBoardFN,
                        alignment: Alignment.center,
                        isExpanded: true,
                        hint: Text(
                          'select_input_board'.tr,
                          style: Styles.instance.getNormalFont(),
                        ),
                        selectedItemBuilder: (BuildContext context) {
                          return c.boards
                              .map<Widget>((BoardsModelEntity value) {
                            return Container(
                              alignment: Alignment.centerRight,
                              child: Text(
                                value.boardName,
                                style: Styles.instance.getHeaderFont(),
                              ),
                            );
                          }).toList();
                        },
                        value: c.boardId == 0 ? null : c.boardId,
                        icon: const Icon(Icons.arrow_downward),
                        elevation: 16,
                        style: TextStyle(
                            color: Get.theme.textTheme.bodyText1!.color!),
                        decoration: InputDecoration(
                            label: Text('input_board'.tr),
                            border: const OutlineInputBorder()),
                        onChanged: (int? newValue) {
                          if (c.boardId != newValue) {
                            c.boardId = newValue ?? 0;
                            if (c.sensorTypeId != 0) {
                              if (c.sensorTypeList
                                  .where(
                                      (element) => element.id == c.sensorTypeId)
                                  .toList()
                                  .isNotEmpty) {
                                c.getSensorListOfInputBoard(c.sensorTypeList
                                    .where((element) =>
                                        element.id == c.sensorTypeId)
                                    .toList()
                                    .first
                                    .sensorTblName!);
                              }
                            }
                            c.getInputDevicesOfInputBoard();
                          }
                        },
                        items: c.boards.map<DropdownMenuItem<int>>(
                            (BoardsModelEntity value) {
                          return DropdownMenuItem<int>(
                            value: value.id,
                            child: ListTile(
                              title: Text(
                                value.boardName,
                                style: Styles.instance.getHeaderFont(),
                              ),
                              leading: CircleAvatar(
                                child: Text(
                                  value.id.toString(),
                                  style: Styles.instance.getHeaderFont(),
                                ), // no matter how big it is, it won't overflow
                              ),
                            ),
                          );
                        }).toList(),
                      ).paddingAll(Dimensions.paddingSizeDefault),
                      DropdownButtonFormField<int>(
                        focusNode: c.inputSensorType,
                        alignment: Alignment.center,
                        isExpanded: true,
                        hint: Text(
                          'select_sensor'.tr,
                          style: Styles.instance.getHeaderFont(),
                        ),
                        selectedItemBuilder: (BuildContext context) {
                          return c.sensorTypeList
                              .map<Widget>((SensorTypeModel value) {
                            return Container(
                              alignment: Alignment.centerRight,
                              child: Text(
                                value.name!.tr,
                                style: Styles.instance.getHeaderFont(),
                              ),
                            );
                          }).toList();
                        },
                        value: c.sensorTypeId == 0 ? null : c.sensorTypeId,
                        icon: const Icon(Icons.arrow_downward),
                        elevation: 16,
                        style: TextStyle(
                            color: Get.theme.textTheme.bodyText1!.color!),
                        decoration: InputDecoration(
                            label: Text('sensor_type'.tr),
                            border: const OutlineInputBorder()),
                        onChanged: (int? newValue) {
                          if (c.sensorTypeId != newValue) {
                            c.sensorTypeId = newValue ?? 0;
                            c.getSensorListOfInputBoard(c.sensorTypeList
                                .where((element) => element.id == newValue)
                                .toList()
                                .first
                                .sensorTblName!);
                          }
                        },
                        items: c.sensorTypeList.map<DropdownMenuItem<int>>(
                            (SensorTypeModel value) {
                          return DropdownMenuItem<int>(
                            value: value.id,
                            child: ListTile(
                              title: Text(
                                value.name!.tr,
                                style: Styles.instance.getNormalFont(),
                              ),
                              leading: CircleAvatar(
                                child: Text(
                                  value.id.toString(),
                                  style: Styles.instance.getHeaderFont(),
                                ), // no matter how big it is, it won't overflow
                              ),
                            ),
                          );
                        }).toList(),
                      ).paddingAll(Dimensions.paddingSizeDefault),
                      Row(
                        mainAxisSize: MainAxisSize.max,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Text(
                              'select_sensors'.tr,
                              style: Styles.instance.getHeaderFont(),
                            ),
                          )
                        ],
                      ).paddingSymmetric(
                          horizontal: Dimensions.paddingSizeDefault,
                          vertical: Dimensions.paddingSizeSmall),
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: 30,
                          maxHeight: Get.height / 2,
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            color: Colors.transparent,
                            border: Border.all(
                              color: Colors.red, // red as border color
                            ),
                          ),
                          child: ListView(
                            physics: const BouncingScrollPhysics(),
                            shrinkWrap: true,
                            children: c.sensorsListDevice.isNotEmpty
                                ? c.sensorsListDevice
                                    .map((e) => ListTile(
                                          title: Text(
                                              e.deviceModelEntity!.deviceName),
                                          subtitle: Text(
                                              e.sensorDetectionEntity.name!),
                                          trailing: c.sensorsSelected.contains(
                                                  e.sensorDetectionEntity.id)
                                              ? Icon(
                                                  Icons.check_circle,
                                                  color: Get.theme.primaryColor,
                                                )
                                              : Icon(
                                                  Icons.check_circle_outline,
                                                  color: Get.theme.primaryColor,
                                                ),
                                          onTap: () {
                                            /*debugPrint('We trust god:' +
                                                jsonEncode(
                                                    e.sensorDetectionEntity));*/
                                            if (c.sensorsSelected.contains(
                                                e.sensorDetectionEntity.id)) {
                                              c.sensorsSelected.remove(
                                                  e.sensorDetectionEntity.id);
                                              c.update();
                                            } else {
                                              c.sensorsSelected.add(
                                                  e.sensorDetectionEntity.id!);
                                              c.update();
                                            }
                                            /*debugPrint('selectedSensors:' +
                                                c.sensorsSelected.toString());*/
                                          },
                                        ))
                                    .toList()
                                : [
                                    ListTile(
                                      title: Text(
                                        'to_view_this_list_please_insert_input_board_and_sensor_type'
                                            .tr,
                                        style: Styles.instance.getNormalFont(),
                                      ),
                                    )
                                  ],
                          ),
                        ),
                      ).paddingSymmetric(
                          horizontal: Dimensions.paddingSizeDefault,
                          vertical: Dimensions.paddingSizeSmall),
                      DropdownButtonFormField<String>(
                        alignment: Alignment.center,
                        isExpanded: true,
                        hint: Text(
                          'select_aggregation_func'.tr,
                          style: Styles.instance.getHeaderFont(),
                        ),
                        selectedItemBuilder: (BuildContext context) {
                          return AppConstants.aggregateFunctions
                              .map<Widget>((String value) {
                            return Container(
                              alignment: Alignment.centerRight,
                              child: Text(
                                value.tr,
                                style: Styles.instance.getHeaderFont(),
                              ),
                            );
                          }).toList();
                        },
                        value: c.aggregateFunc,
                        icon: const Icon(Icons.arrow_downward),
                        elevation: 16,
                        style: TextStyle(
                            color: Get.theme.textTheme.bodyText1!.color!),
                        decoration: InputDecoration(
                            label: Text('aggregate_function'.tr),
                            border: const OutlineInputBorder()),
                        onChanged: (String? newValue) {
                          if (c.aggregateFunc != newValue) {
                            c.aggregateFunc =
                                newValue ?? AppConstants.aggregateFunctions[0];
                          }
                        },
                        items: AppConstants.aggregateFunctions
                            .map<DropdownMenuItem<String>>((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: ListTile(
                              title: Text(
                                value.tr,
                                style: Styles.instance.getNormalFont(),
                              ),
                              leading: CircleAvatar(
                                child: Text(
                                  (AppConstants.aggregateFunctions
                                              .indexOf(value) +
                                          1)
                                      .toString(),
                                  style: Styles.instance.getHeaderFont(),
                                ), // no matter how big it is, it won't overflow
                              ),
                            ),
                          );
                        }).toList(),
                      ).paddingAll(Dimensions.paddingSizeDefault),
                      Row(
                        mainAxisSize: MainAxisSize.max,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Text(
                              'min_devices'.tr,
                              style: Styles.instance.getHeaderFont(),
                            ),
                          )
                        ],
                      ).paddingSymmetric(
                          horizontal: Dimensions.paddingSizeDefault,
                          vertical: Dimensions.paddingSizeSmall),
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: 30,
                          maxHeight: Get.height / 2,
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            color: Colors.transparent,
                            border: Border.all(
                              color: Colors.red, // red as border color
                            ),
                          ),
                          child: ListView(
                            physics: const BouncingScrollPhysics(),
                            shrinkWrap: true,
                            children: c.devicesMin.isNotEmpty
                                ? c.devicesMin
                                    .map((e) => ListTile(
                                          title: Text(
                                              e.deviceModelEntity.deviceName),
                                          subtitle: Text(e
                                              .deviceKindEntity!.deviceKind.tr),
                                          trailing: c.deviceMinSelected
                                                  .contains(
                                                      e.deviceModelEntity.id)
                                              ? Icon(
                                                  Icons.check_circle,
                                                  color: Get.theme.primaryColor,
                                                )
                                              : Icon(
                                                  Icons.check_circle_outline,
                                                  color: Get.theme.primaryColor,
                                                ),
                                          onTap: () {
                                            if (c.deviceMinSelected.contains(
                                                e.deviceModelEntity.id)) {
                                              c.deviceMinSelected.remove(
                                                  e.deviceModelEntity.id);
                                              c.update();
                                            } else {
                                              c.deviceMinSelected
                                                  .add(e.deviceModelEntity.id!);
                                              c.update();
                                            }
                                            /*debugPrint('selectedDevicesMin:' +
                                                c.deviceMinSelected.toString())*/
                                          },
                                        ))
                                    .toList()
                                : [
                                    ListTile(
                                      title: Text(
                                        'to_view_this_list_please_insert_input_board'
                                            .tr,
                                        style: Styles.instance.getNormalFont(),
                                      ),
                                    )
                                  ],
                          ),
                        ),
                      ).paddingSymmetric(
                          horizontal: Dimensions.paddingSizeDefault),
                      Row(
                        mainAxisSize: MainAxisSize.max,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Text(
                              'max_devices'.tr,
                              style: Styles.instance.getHeaderFont(),
                            ),
                          )
                        ],
                      ).paddingSymmetric(
                          horizontal: Dimensions.paddingSizeDefault,
                          vertical: Dimensions.paddingSizeSmall),
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: 30,
                          maxHeight: Get.height / 2,
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            color: Colors.transparent,
                            border: Border.all(
                              color: Get.theme.primaryColor,
                            ),
                          ),
                          child: ListView(
                            physics: const BouncingScrollPhysics(),
                            shrinkWrap: true,
                            children: c.devicesMax.isNotEmpty
                                ? c.devicesMax
                                    .map((e) => ListTile(
                                          title: Text(
                                              e.deviceModelEntity.deviceName),
                                          subtitle: Text(e
                                              .deviceKindEntity!.deviceKind.tr),
                                          trailing: c.deviceMaxSelected
                                                  .contains(
                                                      e.deviceModelEntity.id)
                                              ? Icon(
                                                  Icons.check_circle,
                                                  color: Get.theme.primaryColor,
                                                )
                                              : Icon(
                                                  Icons.check_circle_outline,
                                                  color: Get.theme.primaryColor,
                                                ),
                                          onTap: () {
                                            if (c.deviceMaxSelected.contains(
                                                e.deviceModelEntity.id)) {
                                              c.deviceMaxSelected.remove(
                                                  e.deviceModelEntity.id);
                                              c.update();
                                            } else {
                                              c.deviceMaxSelected
                                                  .add(e.deviceModelEntity.id!);
                                              c.update();
                                            }
                                            /*debugPrint('selectedDevicesMax:' +
                                                c.deviceMaxSelected.toString());*/
                                          },
                                        ))
                                    .toList()
                                : [
                                    ListTile(
                                      title: Text(
                                        'to_view_this_list_please_insert_input_board'
                                            .tr,
                                        style: Styles.instance.getNormalFont(),
                                      ),
                                    )
                                  ],
                          ),
                        ),
                      ).paddingSymmetric(
                          horizontal: Dimensions.paddingSizeDefault)
                    ],
                  ),
                )),
                AppButton(
                  color: Get.theme.primaryColor,
                  textStyle: Get.theme.textTheme.button,
                  // Optional
                  width: Get.width,
                  text: "submit".tr,
                  onTap: () {
                    if (c.checkInputs()) {
                      c.insertConditionSetter().then((value) {
                        Get.back();
                        showCustomSnackBar(
                            value
                                ? 'success_setter_insert'.tr
                                : 'failed_setter_insert'.tr,
                            isError: !value);
                        ConditionSetterListController c = Get.find();
                        c.getConditionSetters();
                      });
                    } else {
                      showCustomSnackBar('required_field_necessary'.tr,
                          isError: true);
                    }
                  },
                ).paddingSymmetric(
                    horizontal: Dimensions.paddingSizeDefault,
                    vertical: Dimensions.paddingSizeDefault)
              ],
            );
          },
        ),
      ),
    );
  }
}
