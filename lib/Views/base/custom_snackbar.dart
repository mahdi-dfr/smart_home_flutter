import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:turkeysh_smart_home/Utils/dimensions.dart';

void showCustomSnackBar(String message, {bool isError = true, String? title}) {
  /*AdvanceSnackBar(
    message: message,
    mode: Mode.MODERN,
    type: isError ? sType.ERROR : sType.SUCCESS,
    tittle: title ?? '',
    isIcon: true,
  ).show(Get.context!);*/
  Get.snackbar(
    message,
    isError ? 'error_message'.tr : 'success_message'.tr,
    leftBarIndicatorColor: isError ? Colors.red[900] : Colors.green[800],
    icon: Icon(
      isError ? Icons.error : Icons.check_circle,
      size: 30,
      color: isError ? Colors.red[900] : Colors.green[900],
    ),
    shouldIconPulse: false,
    backgroundColor: isError ? Colors.red[100] : Colors.lightGreen[200],
    maxWidth: Dimensions.webMaxWidth,
    duration: const Duration(seconds: 3),
    snackStyle: SnackStyle.FLOATING,
    margin: const EdgeInsets.all(Dimensions.paddingSizeSmall),
    borderRadius: Dimensions.radiusSmall,
    isDismissible: true,
    dismissDirection: DismissDirection.horizontal,
  );
}
