import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:syncfusion_flutter_sliders/sliders.dart';
import 'package:turkeysh_smart_home/Controllers/condition_setter_list_controller.dart';
import 'package:turkeysh_smart_home/Helpers/route_helper.dart';
import 'package:turkeysh_smart_home/Helpers/sensor_setter_helper_repo.dart';
import 'package:turkeysh_smart_home/Utils/common_functions.dart';
import 'package:turkeysh_smart_home/Utils/dimensions.dart';
import 'package:turkeysh_smart_home/Utils/sms_functions.dart';
import 'package:turkeysh_smart_home/Utils/styles.dart';
import 'package:turkeysh_smart_home/Views/base/custom_snackbar.dart';
import 'package:turkeysh_smart_home/Widgets/custom_widget_on_off.dart';
import 'package:turkeysh_smart_home/Widgets/my_turkeysh_card.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/sensor_setter_with_device.dart';

// ignore: must_be_immutable
class SensorSetterWidget extends StatelessWidget {
  late SensorSetterWithDevices sensorSetter;
  ConditionSetterListController controller;
  bool isSlidable;

  SensorSetterWidget(
      {Key? key,
      required this.sensorSetter,
      required this.controller,
      this.isSlidable = true})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    Widget child = Padding(
      padding: const EdgeInsets.only(
          top: Dimensions.paddingSizeExtraLarge,
          left: Dimensions.paddingSizeDefault,
          right: Dimensions.paddingSizeDefault,
          bottom: Dimensions.paddingSizeDefault),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            onTap: () {
              sensorSetter.sensorSetterEntity.isOn =
                  !sensorSetter.sensorSetterEntity.isOn!;
              controller.update();
            },
            title: Text(sensorSetter.sensorSetterEntity.name!),
            trailing: CustomWidgetOnOff(
                onChangeOnOff: (val) {
                  sensorSetter.sensorSetterEntity.isOn =
                      !sensorSetter.sensorSetterEntity.isOn!;
                  controller.update();
                },
                onOffInput: sensorSetter.sensorSetterEntity.isOn!),
          ),
          Row(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.center,
            children: controller.editOffset
                ? [
                    Expanded(
                        child: CommonFunctions.myAppTextField(
                            (p0) => null,
                            TextFieldType.PHONE,
                            'enter_offset'.tr,
                            controller.offsetTC)),
                    IconButton(
                        onPressed: () {
                          sensorSetter.sensorSetterEntity.sensorTolerance =
                              int.parse(controller.offsetTC.text);
                          controller.editOffset = false;
                          controller.update();
                        },
                        icon: Icon(
                          Icons.check,
                          color: Get.theme.primaryColor,
                        ))
                  ]
                : [
                    Expanded(
                        child: Text(
                      'offset'.tr,
                      style: Styles.instance.getHeaderFont(),
                    )),
                    Text(
                        '${sensorSetter.sensorSetterEntity.sensorTolerance} ${sensorSetter.sensorTypeModel.unit!.tr}'),
                    IconButton(
                        onPressed: () {
                          controller.offsetTC.text = sensorSetter
                              .sensorSetterEntity.sensorTolerance
                              .toString();
                          controller.editOffset = true;
                          controller.update();
                        },
                        icon: Icon(
                          Icons.edit,
                          color: Get.theme.primaryColor,
                        ))
                  ],
          ),
          Row(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  'min_max_interval'.tr,
                  style: Styles.instance.getNormalFont(),
                ),
              )
            ],
          ).paddingSymmetric(horizontal: Dimensions.paddingSizeDefault),
          Row(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: SfRangeSlider(
                  min: sensorSetter.sensorTypeModel.min,
                  max: sensorSetter.sensorTypeModel.max,
                  values: SfRangeValues(
                      sensorSetter.sensorSetterEntity.sensorMin,
                      sensorSetter.sensorSetterEntity.sensorMax),
                  interval: (sensorSetter.sensorTypeModel.max! -
                              sensorSetter.sensorTypeModel.min!) >
                          1
                      ? 9
                      : 1,
                  showTicks: true,
                  showLabels: true,
                  enableTooltip: true,
                  minorTicksPerInterval:
                      (sensorSetter.sensorSetterEntity.sensorMax! -
                                  sensorSetter.sensorSetterEntity.sensorMin!) >
                              1
                          ? 9
                          : 1,
                  onChanged: (SfRangeValues values) {
                    if (values.start.round() >=
                            sensorSetter.sensorSetterEntity.sensorMinSiren &&
                        values.end.round() <=
                            sensorSetter.sensorSetterEntity.sensorMaxSiren) {
                      sensorSetter.sensorSetterEntity.sensorMin =
                          values.start.round();
                      sensorSetter.sensorSetterEntity.sensorMax =
                          values.end.round();
                    } else {
                      /*showCustomSnackBar('siren_interval_error'.tr,
                          isError: true);*/
                    }
                    controller.update();
                  },
                ),
              )
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  'min_max_siren_interval'.tr,
                  style: Styles.instance.getNormalFont(),
                ),
              )
            ],
          )
              .paddingSymmetric(horizontal: Dimensions.paddingSizeDefault)
              .paddingOnly(top: Dimensions.paddingSizeDefault),
          Row(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: SfRangeSlider(
                  min: sensorSetter.sensorTypeModel.min,
                  max: sensorSetter.sensorTypeModel.max,
                  values: SfRangeValues(
                      sensorSetter.sensorSetterEntity.sensorMinSiren,
                      sensorSetter.sensorSetterEntity.sensorMaxSiren),
                  interval: (sensorSetter.sensorTypeModel.max! -
                              sensorSetter.sensorTypeModel.min!) >
                          1
                      ? 9
                      : 1,
                  showTicks: true,
                  showLabels: true,
                  enableTooltip: true,
                  minorTicksPerInterval: (sensorSetter
                                  .sensorSetterEntity.sensorMaxSiren! -
                              sensorSetter.sensorSetterEntity.sensorMinSiren!) >
                          1
                      ? 9
                      : 1,
                  onChangeEnd: (SfRangeValues values) {},
                  onChanged: (SfRangeValues values) {
                    if (values.start.round() <=
                            sensorSetter.sensorSetterEntity.sensorMin &&
                        values.end.round() >=
                            sensorSetter.sensorSetterEntity.sensorMax) {
                      sensorSetter.sensorSetterEntity.sensorMinSiren =
                          values.start.round();
                      sensorSetter.sensorSetterEntity.sensorMaxSiren =
                          values.end.round();
                    } else {
                      //showCustomSnackBar('siren_interval_error'.tr,
                      //  isError: true);
                    }
                    controller.update();
                  },
                ),
              )
            ],
          ),
          ExpansionTile(
            title: Text(
              'more_properties'.tr,
              style: Styles.instance.getHeaderFont(),
            ),
            children: [
              ExpansionTile(
                  title: Text(
                    '${'aggregate_function'.tr}:',
                    style: Styles.instance.getHeaderFont(),
                  ),
                  //subtitle: Text('Leading expansion arrow icon'),
                  leading: const Icon(Icons.functions),
                  controlAffinity: ListTileControlAffinity.trailing,
                  children: <Widget>[
                    Row(
                      mainAxisSize: MainAxisSize.max,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(sensorSetter.sensorSetterEntity.formula!.tr)
                            .paddingSymmetric(
                                vertical: Dimensions.paddingSizeDefault)
                      ],
                    ),
                  ]).paddingSymmetric(horizontal: Dimensions.paddingSizeSmall),
              ExpansionTile(
                  title: Text(
                    '${'sensors'.tr}:',
                    style: Styles.instance.getHeaderFont(),
                  ),
                  //subtitle: Text('Leading expansion arrow icon'),
                  leading: const Icon(Icons.device_thermostat),
                  controlAffinity: ListTileControlAffinity.trailing,
                  children: <Widget>[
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
                          shrinkWrap: true,
                          children: List.generate(sensorSetter.sensors.length,
                              (index) {
                            return ListTile(
                              title: Text(
                                sensorSetter.sensors[index].deviceModelEntity!
                                    .deviceName,
                                style: Styles.instance.getNormalFont(),
                              ),
                            );
                          }),
                        ),
                      ),
                    ),
                  ]).paddingSymmetric(horizontal: Dimensions.paddingSizeSmall),
              ExpansionTile(
                  title: Text(
                    '${'devices_min'.tr}:',
                    style: Styles.instance.getHeaderFont(),
                  ),
                  //subtitle: Text('Leading expansion arrow icon'),
                  leading: const Icon(Icons.devices),
                  controlAffinity: ListTileControlAffinity.trailing,
                  children: <Widget>[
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
                          shrinkWrap: true,
                          children: List.generate(
                              sensorSetter.devicesMin.length, (index) {
                            return ListTile(
                              title: Text(
                                  sensorSetter.devicesMin[index].deviceName,
                                  style: Styles.instance.getNormalFont()),
                            );
                          }),
                        ),
                      ),
                    ),
                  ]).paddingSymmetric(horizontal: Dimensions.paddingSizeSmall),
              ExpansionTile(
                  title: Text(
                    '${'devices_max'.tr}:',
                    style: Styles.instance.getHeaderFont(),
                  ),
                  //subtitle: Text('Leading expansion arrow icon'),
                  leading: const Icon(Icons.devices),
                  controlAffinity: ListTileControlAffinity.trailing,
                  children: <Widget>[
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
                          shrinkWrap: true,
                          children: List.generate(
                              sensorSetter.devicesMax.length, (index) {
                            return ListTile(
                              title: Text(
                                  sensorSetter.devicesMax[index].deviceName,
                                  style: Styles.instance.getNormalFont()),
                            );
                          }),
                        ),
                      ),
                    ),
                  ]).paddingSymmetric(horizontal: Dimensions.paddingSizeSmall),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                  onPressed: () async {
                    PermissionStatus? sendSMSPermissionStatus =
                        await Permission.sms.status;
                    if (sendSMSPermissionStatus != PermissionStatus.granted) {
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
                          String result = await SMSFunctions.instance
                              .setConditionSetter(
                                  sensorSetterWithDevices: sensorSetter);
                          if (result != '') {
                            var check = await Get.toNamed(
                                RouteHelper.getPinPutRoute(),
                                arguments: {'pin_code': result});
                            bool checkCode = (check == null) ? false : check;
                            if (checkCode) {
                              await SMSFunctions.instance.runQuery(result);
                            }
                          }
                        } else {
                          showCustomSnackBar(
                              'app_does_not_allow_to_send_sms'.tr);
                        }
                      }
                    } else {
                      String result = await SMSFunctions.instance
                          .setConditionSetter(
                              sensorSetterWithDevices: sensorSetter);
                      if (result != '') {
                        var check = await Get.toNamed(
                            RouteHelper.getPinPutRoute(),
                            arguments: {'pin_code': result});
                        bool checkCode = (check == null) ? false : check;
                        if (checkCode) {
                          await SMSFunctions.instance.runQuery(result);
                        }
                      }
                    }
                  },
                  icon: Icon(
                    Icons.send,
                    color: Get.theme.primaryColor,
                  ))
            ],
          )
        ],
      ),
    );
    Widget? leftCorner =
        CommonFunctions.getLeftCorner(sensorSetter.gsmControllerBoard);
    Widget? rightCorner =
        CommonFunctions.getRightCorner(sensorSetter.wifiControllerBoard);
    return MyTurkeyshCard(
      cornerLeftWidget: leftCorner,
      cornerRightWidget: rightCorner,
      imageRight: -100,
      imageLeft: -100,
      imageWidth: 300,
      imageHeight: 300,
      actionPane: ActionPane(
        // A motion is a widget used to control how the pane animates.
        motion: const ScrollMotion(),
        extentRatio: 0.8,
        closeThreshold: 0.4,
        dragDismissible: true,
        openThreshold: .2,
        // A pane can dismiss the widget.
        //dismissible: DismissiblePane(onDismissed: () {}),
        // All actions are defined in the children parameter.
        children: [
          // A WidgetAction can have an icon and/or a label.
          /*SlidableAction(
                    onPressed: (context) {
                      showConfirmDialogCustom(context,
                          cancelable: false,
                          positiveText: 'edit'.tr,
                          negativeText: 'cancel'.tr,
                          onAccept: (context) {
                            //Todo goto edit Temp Setter
                          },
                          title: 'edit_confirmation_question_text'.tr,
                          dialogType: DialogType.UPDATE,
                          onCancel: (context) {
                            Navigator.pop(context);
                          });
                    },
                    backgroundColor: Get.theme.primaryColor.withOpacity(.8),
                    foregroundColor: Colors.white,
                    icon: Icons.edit,
                    label: 'edit_device'.tr,
                  ),*/
          SlidableAction(
            onPressed: (context) {
              showConfirmDialogCustom(context,
                  positiveText: 'delete'.tr,
                  negativeText: 'cancel'.tr, onAccept: (context) async {
                bool result = await SensorSetterHelperRepo.instance
                    .deleteSensorSetter(sensorSetter.sensorSetterEntity.id!);
                showCustomSnackBar(
                    result
                        ? 'condition_deleted_successfully'
                        : 'condition_delete_filed',
                    isError: !result);
                controller.getConditionSetters();
              },
                  title: 'delete_confirmation_question_text'.tr,
                  dialogType: DialogType.DELETE);
            },
            backgroundColor: Get.theme.primaryColor.withOpacity(.6),
            foregroundColor: Colors.white,
            icon: Icons.delete,
            label: 'delete_condition'.tr,
          ),
        ],
      ),
      isSlidable: isSlidable,
      myWidget: child,
    );
  }
}
