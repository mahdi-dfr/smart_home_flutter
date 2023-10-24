import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:turkeysh_smart_home/Controllers/device_input_controller.dart';
import 'package:turkeysh_smart_home/Controllers/device_list_controller.dart';
import 'package:turkeysh_smart_home/Utils/common_functions.dart';
import 'package:turkeysh_smart_home/Utils/dimensions.dart';
import 'package:turkeysh_smart_home/Utils/styles.dart';
import 'package:turkeysh_smart_home/Views/base/custom_snackbar.dart';
import 'package:turkeysh_smart_home/Widgets/custom_app_bar.dart';
import 'package:turkeysh_smart_home/data/model/db_models/device_kind_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/room_model_entity.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/device_kinds_unique_with_board.dart';

class DeviceInputScreen extends StatelessWidget {
  const DeviceInputScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    DeviceInputController deviceInputCL = Get.find<DeviceInputController>();
    deviceInputCL.init();
    return SafeArea(
      child: Scaffold(
          appBar: CustomAppBar(
            height: Dimensions.defaultAppbarHeightSmall,
            titleWidget: Text('device_input'.tr),
          ),
          body: Column(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: GetBuilder<DeviceInputController>(
                  init: DeviceInputController(),
                  builder: (c) {
                    return SingleChildScrollView(
                        child: Column(
                      children: [
                        CommonFunctions.myAppTextField(
                            (p0) => c.edited = true,
                            TextFieldType.NAME,
                            'device_name'.tr,
                            c.deviceNameTC),
                        DropdownButtonFormField<int>(
                          alignment: Alignment.center,
                          isExpanded: true,
                          hint: Text(
                            'select_room'.tr,
                            style: Styles.instance.getHeaderFont(),
                          ),
                          selectedItemBuilder: (BuildContext context) {
                            return c.rooms.map<Widget>((RoomModelEntity value) {
                              return Container(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  value.roomName,
                                  style: Styles.instance.getHeaderFont(),
                                ),
                              );
                            }).toList();
                          },
                          value: c.roomIdTC.text.isNotEmpty
                              ? int.parse(c.roomIdTC.text)
                              : null,
                          icon: const Icon(Icons.arrow_downward),
                          elevation: 16,
                          style: TextStyle(
                              color: Get.theme.textTheme.bodyText1!.color!),
                          decoration: InputDecoration(
                              label: Text('room_id_label'.tr),
                              border: const OutlineInputBorder()),
                          onChanged: (int? newValue) {
                            if (c.roomIdTC.text != newValue.toString()) {
                              c.roomIdTC.text = newValue.toString();
                              c.edited = true;
                            }
                          },
                          items: c.rooms.map<DropdownMenuItem<int>>(
                              (RoomModelEntity value) {
                            return DropdownMenuItem<int>(
                              value: value.id,
                              child: ListTile(
                                title: Text(value.roomName),
                                leading: CircleAvatar(
                                  backgroundImage: FileImage(File(value
                                      .roomImage!)), // no matter how big it is, it won't overflow
                                ),
                              ),
                            );
                          }).toList(),
                        ).paddingAll(Dimensions.paddingSizeDefault),
                        /*CommonFunctions().myAppTextField(
                            (p0) => c.edited = true,
                            TextFieldType.NAME,
                            'last_state'.tr,
                            c.lastStateTC),*/
                        DropdownButtonFormField<int>(
                          alignment: Alignment.center,
                          isExpanded: true,
                          hint: Text(
                            'select_device_kind'.tr,
                            style: Styles.instance.getNormalFont(),
                          ),
                          selectedItemBuilder: (BuildContext context) {
                            return c.deviceKinds
                                .map<Widget>((DeviceKindEntity value) {
                              return Container(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  value.deviceKind.tr,
                                  style: Styles.instance.getHeaderFont(),
                                ),
                              );
                            }).toList();
                          },
                          value: c.deviceKindIdTC.text.isNotEmpty
                              ? int.parse(c.deviceKindIdTC.text)
                              : null,
                          icon: const Icon(Icons.arrow_downward),
                          elevation: 16,
                          style: TextStyle(
                              color: Get.theme.textTheme.bodyText1!.color!),
                          decoration: InputDecoration(
                              label: Text('device_kind_label'.tr),
                              border: const OutlineInputBorder()),
                          onChanged: (int? newValue) {
                            if (c.deviceKindIdTC.text != newValue.toString()) {
                              c.deviceKindIdTC.text = newValue.toString();
                              c.edited = true;
                              c.deviceKindIdIdTC.text = '';
                              c.getActiveDeviceKindRelays();
                            }
                            if (kDebugMode) {
                              print(
                                  'c.deviceKindIdIdTC.text:${c.deviceKindIdIdTC.text}');
                            }
                          },
                          items: c.deviceKinds.map<DropdownMenuItem<int>>(
                              (DeviceKindEntity value) {
                            return DropdownMenuItem<int>(
                              value: value.id,
                              child: ListTile(
                                title: Text(value.deviceKind.tr),
                                leading: CircleAvatar(
                                  backgroundColor: Get.theme.primaryColor,
                                  child: Text(value.id
                                      .toString()), // no matter how big it is, it won't overflow
                                ),
                              ),
                            );
                          }).toList(),
                        ).paddingAll(Dimensions.paddingSizeDefault),
                        DropdownButtonFormField<int>(
                          alignment: Alignment.center,
                          isExpanded: true,
                          hint: Text(
                            'first_device_kind'.tr,
                            style: Styles.instance.getNormalFont(),
                          ),
                          value: c.deviceKindIdIdTC.text.isNotEmpty
                              ? int.parse(c.deviceKindIdIdTC.text)
                              : null,
                          icon: const Icon(Icons.arrow_downward),
                          elevation: 16,
                          style: TextStyle(
                              color: Get.theme.textTheme.bodyText1!.color!),
                          selectedItemBuilder: (BuildContext context) {
                            return c.devAllInstanceWithBoard.map<Widget>(
                                (DeviceKindsUniqueWithBoard value) {
                              return Container(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  value.deviceKindsUnique!.name!,
                                  style: Styles.instance.getHeaderFont(),
                                ),
                              );
                            }).toList();
                          },
                          decoration: InputDecoration(
                              label: Text('device_kind_id_id'.tr),
                              border: const OutlineInputBorder()),
                          onChanged: (int? newValue) {
                            c.deviceKindIdIdTC.text = newValue.toString();
                            c.edited = true;
                            c.update();
                          },
                          items: c.devAllInstanceWithBoard
                              .map<DropdownMenuItem<int>>(
                                  (DeviceKindsUniqueWithBoard value) {
                            return DropdownMenuItem<int>(
                              value: value.deviceKindsUnique!.id,
                              child: ListTile(
                                subtitle: Text(
                                    '${'board_num:'.tr} ${value.boardsModelEntity!.uniqueID} - ${'board_name'.tr}: ${value.boardsModelEntity!.boardName}'),
                                title: Text(value.deviceKindsUnique!.name!),
                                leading: CircleAvatar(
                                  backgroundColor: Get.theme.primaryColor,
                                  child: Text(value.deviceKindsUnique!.uniqueId
                                      .toString()), // no matter how big it is, it won't overflow
                                ),
                              ),
                            );
                          }).toList(),
                        ).paddingAll(Dimensions.paddingSizeDefault),
                      ],
                    ));
                  },
                ),
              ),
              AppButton(
                width: Get.width,
                text: "submit".tr,
                color: Get.theme.primaryColor,
                textStyle: Get.theme.textTheme.button,
                // Optional // Optional
                onTap: () {
                  if (kDebugMode) {
                    print('im here1111');
                  }
                  if (deviceInputCL.deviceNameTC.text.isEmpty ||
                      deviceInputCL.roomIdTC.text.isEmpty ||
                      /*deviceInputCL.lastStateTC.text.isEmpty ||*/
                      deviceInputCL.deviceKindIdTC.text.isEmpty ||
                      deviceInputCL.deviceKindIdIdTC.text.isEmpty) {
                    showCustomSnackBar('fill_required'.tr);
                  } else {
                    deviceInputCL.insertOrEditDevice().then((value) {
                      DeviceListController c = Get.find<DeviceListController>();
                      c.getData();
                      Get.back();
                      showCustomSnackBar(
                          value
                              ? 'success_device_insert'.tr
                              : 'failed_device_insert'.tr,
                          isError: !value);
                      if (value) {
                        DeviceListController deviceCL =
                            Get.find<DeviceListController>();
                        deviceCL.getData();
                      }
                    });
                  }
                },
              ).paddingSymmetric(
                  horizontal: Dimensions.paddingSizeDefault,
                  vertical: Dimensions.paddingSizeDefault),
            ],
          )),
    );
  }
}
