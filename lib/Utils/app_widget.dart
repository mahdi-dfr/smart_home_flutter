import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:turkeysh_smart_home/Utils/app_colors.dart';

Widget commonCacheImageWidget(String? url, double? height,
    {double? width, BoxFit? fit}) {
  if (url.validate().startsWith('http')) {
    if (isMobile) {
      return CachedNetworkImage(
        placeholder:
        placeholderWidgetFn() as Widget Function(BuildContext, String)?,
        imageUrl: '$url',
        height: height,
        width: width,
        fit: fit,
      );
    } else {
      return Image.network(url!, height: height, width: width, fit: fit);
    }
  } else {
    return Image.asset(url!, height: height, width: width, fit: fit);
  }
}

Widget commonFileImageWidget(String? loc, double? height,
    {double? width, BoxFit? fit}) {
  return Image.file(
    File(loc!),
    width: width!,
    height: height!,
    fit: fit!,
  );
}

Function(BuildContext, String) placeholderWidgetFn() =>
        (_, s) => placeholderWidget();

Widget placeholderWidget() =>
    Image.asset('assets/images/LikeButton/image/grey.jpg', fit: BoxFit.cover);

InputDecoration inputDecoration({String? label, String? prefixText}) {
  return InputDecoration(
    enabledBorder: OutlineInputBorder(
      borderRadius: const BorderRadius.all(Radius.circular(8)),
      borderSide: BorderSide(
          color: Get.isDarkMode ? Colors.white30 : Colors.grey[200]!),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: const BorderRadius.all(Radius.circular(8)),
      borderSide: BorderSide(
          color: Get.isDarkMode ? Colors.white30 : Colors.grey[300]!),
    ),
    filled: true,
    fillColor: Get.isDarkMode ? Colors.white12 : Colors.grey[100],
    labelText: label,
    labelStyle: secondaryTextStyle(),
    prefixText: prefixText,
    alignLabelWithHint: true,
  );
}

BoxDecoration boxDecoration({double radius = 2,
  Color color = Colors.transparent,
  Color? bgColor,
  var showShadow = false}) {
  return BoxDecoration(
    color: bgColor ?? appBarBackgroundColor,
    boxShadow: showShadow
        ? defaultBoxShadow(shadowColor: shadowColorGlobal)
        : [const BoxShadow(color: Colors.transparent)],
    border: Border.all(color: color),
    borderRadius: BorderRadius.all(Radius.circular(radius)),
  );
}