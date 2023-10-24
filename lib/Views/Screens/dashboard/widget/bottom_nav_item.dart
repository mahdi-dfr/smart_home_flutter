import 'package:flutter/material.dart';
import 'package:turkeysh_smart_home/Utils/styles.dart';

class BottomNavItem extends StatelessWidget {
  final IconData iconData;
  final String? title;
  final Function? onTap;
  final bool isSelected;

  const BottomNavItem(
      {Key? key,
      required this.iconData,
      this.title,
      this.onTap,
      this.isSelected = false})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          icon: Icon(iconData,
              color: isSelected ? Theme.of(context).primaryColor : Colors.grey,
              size: 25),
          onPressed: () => onTap!(),
        ),
        title == null
            ? Container()
            : Text(title.toString(),
                textAlign: TextAlign.center,
                style: Styles.instance.getNormalFont().copyWith(
                      color: isSelected
                          ? Theme.of(context).primaryColor
                          : Colors.grey,
                    ))
      ],
    );
  }
}
