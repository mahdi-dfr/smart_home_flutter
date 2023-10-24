import 'package:flutter/material.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:turkeysh_smart_home/Utils/styles.dart';

Widget drawerItemList(
    {required Widget icon,
    required String title,
    required GlobalKey<ScaffoldState> scaffoldKey,
    Function? onTap}) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.start,
    crossAxisAlignment: CrossAxisAlignment.end,
    mainAxisSize: MainAxisSize.max,
    children: [
      icon,
      10.width,
      Text(title, style: Styles.instance.getHeaderFont()),
    ],
  ).onTap(() {
    scaffoldKey.currentState!.openEndDrawer();
    if (onTap != null) {
      onTap();
    }
  });
}
