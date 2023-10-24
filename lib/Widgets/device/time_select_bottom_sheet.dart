import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:turkeysh_smart_home/Controllers/device_list_controller.dart';
import 'package:turkeysh_smart_home/Utils/app_constants.dart';
import 'package:turkeysh_smart_home/Utils/common_functions.dart';
import 'package:turkeysh_smart_home/Utils/dimensions.dart';
import 'package:turkeysh_smart_home/Utils/styles.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/my_time.dart';

// ignore: must_be_immutable
class TimeSelectBottomSheet extends StatelessWidget {
  MyTime myTime;
  DeviceListController controller;
  MyTime _myTime = MyTime(days: []);

  TimeSelectBottomSheet(
      {Key? key, required this.controller, required this.myTime})
      : super(key: key) {
    //debugPrint('23:' + myTime.convertMyTimeToString());
    //debugPrint('24:' + _myTime.convertMyTimeToString());
    _myTime = myTime;
    //if (_myTime == MyTime(days: [])) {}
    //debugPrint('25:' + myTime.convertMyTimeToString());
  }

  @override
  Widget build(BuildContext context) {
    //debugPrint(Get.height.toString());
    return GetBuilder<DeviceListController>(
      //init: DeviceListController(),
      //assignId: true,
      builder: (logic) {
        return Container(
          width: Dimensions.webMaxWidth,
          height: Get.height * .8,
          padding: const EdgeInsets.symmetric(
              horizontal: Dimensions.paddingSizeSmall),
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            color: Theme.of(context).cardColor,
          ),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            InkWell(
              onTap: () => Get.back(result: myTime),
              child: const Icon(Icons.keyboard_arrow_down_rounded, size: 30),
            ),
            const SizedBox(height: Dimensions.paddingSizeExtraSmall),
            Expanded(
                child: Card(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ListTile(
                    title: Text(
                      'time_on'.tr,
                      style: Styles.instance.getNormalFont(),
                    ),
                    subtitle: Text(_myTime.timeOn == null
                        ? ''
                        : MyTime.formatTimeOfDay(_myTime.timeOn!)),
                    trailing: ElevatedButton(
                      onPressed: () async {
                        TimeOfDay? time = await CommonFunctions.selectTime(
                            context, _myTime.timeOn ?? TimeOfDay.now());
                        if (time != null) {
                          _myTime.timeOn = time;
                          logic.update();
                        }
                      },
                      child: Text("select_time".tr),
                    ),
                  ),
                  ListTile(
                    title: Text(
                      'time_off'.tr,
                      style: Styles.instance.getNormalFont(),
                    ),
                    subtitle: Text(_myTime.timeOff == null
                        ? ''
                        : MyTime.formatTimeOfDay(_myTime.timeOff!)),
                    trailing: ElevatedButton(
                      onPressed: () async {
                        TimeOfDay? time = await CommonFunctions.selectTime(
                            context, _myTime.timeOff ?? TimeOfDay.now());
                        if (time != null) {
                          _myTime.timeOff = time;
                          logic.update();
                        }
                      },
                      child: Text("select_time".tr),
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemBuilder: (context, index) {
                        return CheckboxListTile(
                            activeColor: Get.theme.primaryColor,
                            value: _myTime.days.contains(index),
                            title: Text(
                              AppConstants.wwekDays[index].tr,
                              style: Styles.instance.getNormalFont(),
                            ),
                            onChanged: (val) {
                              if (val!) {
                                _myTime.days.add(index);
                              } else {
                                _myTime.days.remove(index);
                              }
                              logic.update();
                              //debugPrint('days:' + _myTime.days.toString());
                            });
                      },
                      itemCount: AppConstants.wwekDays.length,
                    ),
                  )
                ],
              ),
              elevation: Dimensions.elevationAppBar,
            )),
            AppButton(
              color: Get.theme.primaryColor,
              textStyle: Get.theme.textTheme.button,
              // Optional
              width: Get.width,
              text: "select_time".tr,
              onTap: () {
                Get.back(result: _myTime);
                logic.update();
              },
            ).paddingSymmetric(
                horizontal: Dimensions.paddingSizeDefault,
                vertical: Dimensions.paddingSizeDefault),
            const SizedBox(height: Dimensions.paddingSizeSmall),
          ]),
        );
      },
    );
  }
}
