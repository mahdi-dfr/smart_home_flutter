import 'package:flutter/material.dart';
import 'package:showcaseview/showcaseview.dart';
class MyShowCaseWidget extends StatelessWidget {
  const MyShowCaseWidget({Key? key, required this.builder, this.blurValue})
      : super(key: key);
  final WidgetBuilder builder;
  final double? blurValue;
  @override
  Widget build(BuildContext context) {
    return ShowCaseWidget(
      blurValue: blurValue ?? 0,
      onStart: (index, key) {
        Scrollable.ensureVisible(key.currentContext!,
            duration: const Duration(milliseconds: 0));
      },
      onComplete: (index, key) {
        //debugPrint('onComplete: $index, $key');
      },
      builder: Builder(builder: builder),
    );
  }}