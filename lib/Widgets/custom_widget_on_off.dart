import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

// ignore: must_be_immutable
class CustomWidgetOnOff extends StatelessWidget {
  late bool onOff;
  String onText = 'on'.tr;
  String offText = 'off'.tr;
  Color onColor = Get.theme.primaryColor;
  Color offColor = Get.theme.disabledColor;
  IconData onIcon = Icons.lightbulb_outline;
  IconData offIcon = Icons.power_settings_new;
  late ValueChanged<bool>? onChangeOnOff;

  CustomWidgetOnOff(
      {Key? key,
      required bool onOffInput,
      required this.onChangeOnOff,
      String? onNewText,
      String? offNewText,
      Color? onNewColor,
      Color? offNewColor,
      IconData? onNewIcon,
      IconData? offNewIcon})
      : super(key: key) {
    onOff = onOffInput;
    if (onNewText != null) {
      onText = onNewText;
    }
    if (onNewColor != null) {
      onColor = onNewColor;
    }
    if (onNewIcon != null) {
      onIcon = onNewIcon;
    }
    if (offNewIcon != null) {
      offIcon = offNewIcon;
    }
    if (offNewText != null) {
      offText = offNewText;
    }
    if (offNewColor != null) {
      offColor = offNewColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoSwitch(
      value: onOff,
      onChanged: onChangeOnOff,
      activeColor: onColor,
    );
    /*return RollingSwitch.icon(
      //enableDrag: false,
      onChanged: (bool state) {
        */ /*if (kDebugMode) {
          print('turned ${(state) ? 'on' : 'off'}');
        }*/ /*
        onChangeOnOff(state);
      },
      initialState: onOff,
      rollingInfoRight: RollingIconInfo(
          icon: onIcon,
          text: Text(onText,
              style: Styles.instance
                  .getNormalFont()
                  .copyWith(color: Colors.white)),
          backgroundColor: onColor),
      rollingInfoLeft: RollingIconInfo(
        icon: offIcon,
        backgroundColor: offColor,
        text: Text(
          offText,
          style: Styles.instance.getNormalFont(),
        ),
      ),
    );*/
  }
}
