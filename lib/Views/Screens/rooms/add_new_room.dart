import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:turkeysh_smart_home/Controllers/add_new_room_controller.dart';
import 'package:turkeysh_smart_home/Utils/common_functions.dart';
import 'package:turkeysh_smart_home/Utils/dimensions.dart';
import 'package:turkeysh_smart_home/Views/base/custom_snackbar.dart';
import 'package:turkeysh_smart_home/Widgets/custom_app_bar.dart';

class AddNewRoom extends StatelessWidget {
  const AddNewRoom({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    AddNewRoomController addNewRoomController =
        Get.find<AddNewRoomController>();
    addNewRoomController.init();
    return SafeArea(
      child: Scaffold(
        //resizeToAvoidBottomInset: false,
        appBar: CustomAppBar(
          height: Dimensions.defaultAppbarHeightSmall,
          titleWidget: Text('add_new_room'.tr),
        ),
        body: Column(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
                child: SingleChildScrollView(
              scrollDirection: Axis.vertical,
              child: GetBuilder<AddNewRoomController>(
                init: AddNewRoomController(),
                builder: (c) {
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      CommonFunctions.myAppTextField(
                          (p0) => c.edited = true,
                          TextFieldType.NAME,
                          'room_name'.tr,
                          c.textEditingController!),
                      DottedBorderWidget(
                          child: Container(
                        color: Get.theme.disabledColor,
                        child: c.imageSelected == null
                            ? Center(child: Text('no_image_selected'.tr))
                            : Image.file(File(c.imageSelected!.path)),
                        height: 200,
                        width: Get.width,
                      )).paddingAll(Dimensions.paddingSizeDefault),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                              decoration: BoxDecoration(
                                  color: Colors.white,
                                  border: Border.all(color: Colors.grey),
                                  borderRadius: BorderRadius.circular(
                                      Dimensions.radiusDefault),
                                  boxShadow: [
                                    BoxShadow(color: Get.theme.highlightColor)
                                  ]),
                              child: IconButton(
                                icon: Icon(
                                  Icons.folder,
                                  color: Get.theme.primaryColor,
                                ),
                                iconSize: 50.0,
                                onPressed: () {
                                  c.getImageFromGallery();
                                },
                              )).paddingAll(Dimensions.paddingSizeLarge),
                          Container(
                              decoration: BoxDecoration(
                                  color: Colors.white,
                                  border: Border.all(color: Colors.grey),
                                  borderRadius: BorderRadius.circular(
                                      Dimensions.radiusDefault),
                                  boxShadow: [
                                    BoxShadow(color: Get.theme.highlightColor)
                                  ]),
                              child: IconButton(
                                icon: Icon(
                                  Icons.camera_alt,
                                  color: Get.theme.primaryColor,
                                ),
                                iconSize: 50.0,
                                onPressed: () {
                                  c.getImageFromCam();
                                },
                              )).paddingAll(Dimensions.paddingSizeLarge)
                        ],
                      )
                    ],
                  );
                },
              ),
            )),
            AppButton(
              width: Get.width,
              text: "submit".tr,
              color: Get.theme.primaryColor,
              textStyle: Get.theme.textTheme.button,
              // Optional
              onTap: () {
                if (addNewRoomController.textEditingController!.text == '') {
                  showCustomSnackBar('field_required'.tr, isError: true);
                } else if (addNewRoomController.imageSelected == null) {
                  showCustomSnackBar('no_image_selected'.tr, isError: true);
                } else {
                  addNewRoomController.insertOrEditRoom().then((value) {
                    Get.back();
                    showCustomSnackBar(
                        value
                            ? 'success_room_insert'.tr
                            : 'failed_room_insert'.tr,
                        isError: !value);
                  });
                }
              },
            ).paddingSymmetric(
                horizontal: Dimensions.paddingSizeDefault,
                vertical: Dimensions.paddingSizeDefault),
          ],
        ),
      ),
    );
  }
}
