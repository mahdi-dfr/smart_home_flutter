import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:turkeysh_smart_home/Utils/common_functions.dart';
import 'package:turkeysh_smart_home/Utils/dimensions.dart';
import 'package:turkeysh_smart_home/Utils/styles.dart';
import 'package:turkeysh_smart_home/Views/Screens/condition_setters/list/condition_setter_list_screen.dart';
import 'package:turkeysh_smart_home/Views/Screens/dashboard/widget/bottom_nav_item.dart';
import 'package:turkeysh_smart_home/Views/Screens/dashboard/widget/drawer.dart';
import 'package:turkeysh_smart_home/Views/Screens/scenario/list/scenario_list_screen.dart';
import 'package:turkeysh_smart_home/Widgets/keys.dart';
import 'package:turkeysh_smart_home/Widgets/showcase/my_show_case.dart';
import '../home/home.dart';

class DashboardScreen extends StatefulWidget {
  final int pageIndex;

  const DashboardScreen({Key? key, required this.pageIndex}) : super(key: key);

  @override
  DashboardScreenState createState() => DashboardScreenState();
}

class DashboardScreenState extends State<DashboardScreen> {
  late PageController _pageController;
  int _pageIndex = 0;
  late List<Widget> _screens;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();
  bool _canExit = false;

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) =>
        CommonFunctions.showCaseStart(
            context, [one, two, three, four, five, six]));
    super.initState();
    _pageIndex = widget.pageIndex;
    _pageController = PageController(initialPage: widget.pageIndex);
    _screens = [
      const HomeScreen(),
      const ScenarioListScreen(),
      Container(
        color: Colors.black,
      ),
      const ConditionSetterListScreen(),
      const HomeScreen(),
    ];
    Future.delayed(const Duration(seconds: 1), () {
      setState(() {});
    });
    /*if(GetPlatform.isMobile) {
      NetworkInfo.checkConnectivity(_scaffoldKey.currentContext);
    }*/
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (_pageIndex != 0) {
          _setPage(0);
          return false;
        } else {
          if (_canExit) {
            return true;
          } else {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text('back_press_again_to_exit'.tr,
                  style: Styles.instance
                      .getHeaderFont()
                      .copyWith(color: Colors.white)),
              behavior: SnackBarBehavior.floating,
              backgroundColor: Get.theme.primaryColor,
              duration: const Duration(seconds: 2),
              margin: const EdgeInsets.all(Dimensions.paddingSizeSmall),
            ));
            _canExit = true;
            Timer(const Duration(seconds: 2), () {
              _canExit = false;
            });
            return false;
          }
        }
      },
      child: Scaffold(
        drawer: MyDrawerWidget(scaffoldKey: _scaffoldKey),
        key: _scaffoldKey,
        floatingActionButton: FloatingActionButton(
          heroTag: 'mainFAB',
          elevation: 5,
          backgroundColor: _pageIndex == 2
              ? Theme.of(context).primaryColor
              : Theme.of(context).cardColor,
          onPressed: () => _setPage(2),
          child: Icon(Icons.monitor,
              color: _pageIndex == 2
                  ? Theme.of(context).cardColor
                  : Theme.of(context).disabledColor,
              size: 30),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        bottomNavigationBar: BottomAppBar(
          elevation: 5,
          notchMargin: 5,
          clipBehavior: Clip.antiAlias,
          shape: const CircularNotchedRectangle(),
          child: Padding(
            padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
            child: Row(
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                //crossAxisAlignment: CrossAxisAlignment.,
                children: [
                  MyShowCase(
                      myKey: one,
                      description: 'home_desc'.tr,
                      child: BottomNavItem(
                          iconData: Icons.home,
                          title: 'home'.tr,
                          isSelected: _pageIndex == 0,
                          onTap: () => _setPage(0))),
                  MyShowCase(
                      myKey: two,
                      description: 'scenario_desc'.tr,
                      child: BottomNavItem(
                          iconData: Icons.favorite,
                          title: 'Scenarios'.tr,
                          isSelected: _pageIndex == 1,
                          onTap: () => _setPage(1))),
                  MyShowCase(
                      myKey: three,
                      description: 'condition_desc'.tr,
                      child: BottomNavItem(
                          iconData: Icons.vertical_align_center_rounded,
                          title: 'condition'.tr,
                          isSelected: _pageIndex == 3,
                          onTap: () => _setPage(3))),
                  MyShowCase(
                      myKey: four,
                      description: 'menu_desc'.tr,
                      child: BottomNavItem(
                          iconData: Icons.menu,
                          isSelected: _pageIndex == 4,
                          onTap: () {
                            _scaffoldKey.currentState!.openDrawer();
                          }))
                ]),
          ),
        ),
        body: PageView.builder(
          controller: _pageController,
          itemCount: _screens.length,
          physics: const NeverScrollableScrollPhysics(),
          itemBuilder: (context, index) {
            return _screens[index];
          },
        ),
      ),
    );
  }

  void _setPage(int pageIndex) {
    setState(() {
      _pageController.jumpToPage(pageIndex);
      _pageIndex = pageIndex;
    });
  }
}
