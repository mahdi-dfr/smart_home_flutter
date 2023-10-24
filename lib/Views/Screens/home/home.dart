import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:turkeysh_smart_home/Controllers/home_controller.dart';
import 'package:turkeysh_smart_home/Helpers/route_helper.dart';
import 'package:turkeysh_smart_home/Utils/app_widget.dart';
import 'package:turkeysh_smart_home/Utils/dimensions.dart';
import 'package:turkeysh_smart_home/Utils/images.dart';
import 'package:turkeysh_smart_home/Utils/styles.dart';
import 'package:turkeysh_smart_home/Widgets/custom_app_bar_delegate.dart';
import 'package:turkeysh_smart_home/Widgets/keys.dart';
import 'package:turkeysh_smart_home/Widgets/my_turkeysh_card.dart';
import 'package:turkeysh_smart_home/Widgets/showcase/my_show_case.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Widget widget = SafeArea(
        child: GetBuilder<HomeController>(
            init: HomeController(),
            builder: (c) {
              c.ctx = context;
              return Scaffold(
                backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                body: CustomScrollView(
                  slivers: [
                    const SliverPersistentHeader(
                        floating: true,
                        pinned: true,
                        delegate: SliverCustomAppBar(
                          lottieAssetSrc: Images.lottieHome2,
                          maxHeight: Dimensions.defaultAppbarHeightLarge,
                          minHeight: Dimensions.defaultAppbarHeightExtraSmall,
                        )),
                    SliverList(
                      delegate: SliverChildListDelegate([
                        MyShowCase(
                            myKey: five,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.max,
                              children: [
                                Expanded(
                                  child: Text(
                                    'rooms'.tr,
                                    style: Styles.instance.getTopHeaderFont(),
                                  ),
                                ),
                              ],
                            ).paddingSymmetric(horizontal: 20, vertical: 5),
                            description: 'rooms_desc'.tr),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: List.generate(
                              c.rooms.length + 1,
                              (index) {
                                if (index == c.rooms.length) {
                                  return MyTurkeyshCard(
                                    imageRight: -200,
                                    imageLeft: -200,
                                    imageWidth: 500,
                                    imageHeight: 500,
                                    myWidget: GestureDetector(
                                      onTap: () {
                                        Get.toNamed(
                                            RouteHelper.getAddNewRoomRoute(),
                                            arguments: {'id': '0'});
                                        //c.deleteRooms();
                                      },
                                      child: DottedBorderWidget(
                                        dotsWidth: 20,
                                        strokeWidth: 5,
                                        radius: 20,
                                        color: Get.theme.primaryColor,
                                        child: SizedBox(
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Icon(
                                                Icons.add,
                                                size: 60,
                                                color: Get.theme.primaryColor,
                                              ),
                                              Text(
                                                'add_room'.tr,
                                                style: Styles.instance
                                                    .getHeaderFont(),
                                              )
                                            ],
                                          ),
                                          height: Get.height * 0.4,
                                          width: Get.width * 0.8 - 26,
                                        ),
                                      ).paddingAll(Dimensions.paddingSizeSmall),
                                    ),
                                  );
                                } else {
                                  return InkWell(
                                    child: Stack(
                                      clipBehavior: Clip.hardEdge,
                                      children: [
                                        Container(
                                          height: Get.height * 0.38,
                                          width: Get.width * 0.8 - 26,
                                          margin: const EdgeInsets.only(
                                              top: 30, bottom: 10),
                                          decoration: BoxDecoration(
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black
                                                    .withOpacity(0.2),
                                                blurRadius: 4.0,
                                                // shadow
                                                spreadRadius: .5,
                                                // set effect of extending the shadow
                                                offset: const Offset(
                                                  0.0,
                                                  5.0,
                                                ),
                                              )
                                            ],
                                            borderRadius:
                                                BorderRadius.circular(16),
                                            //backgroundColor: Get.theme.primaryColor,
                                            gradient: const LinearGradient(
                                              colors: [
                                                Color.fromRGBO(255, 0, 0, .8),
                                                Color.fromRGBO(255, 0, 0, .7),
                                                Color.fromRGBO(255, 0, 0, 1),
                                              ],
                                              begin: Alignment.centerLeft,
                                              end: Alignment.centerRight,
                                            ),
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisAlignment:
                                                MainAxisAlignment.end,
                                            children: [
                                              Text(c.rooms[index].roomName,
                                                  style: Styles.instance
                                                      .getHeaderFont()
                                                      .copyWith(
                                                          color: Colors.white)),
                                              8.height,
                                              Text(c.rooms[index].id.toString(),
                                                  style: Styles.instance
                                                      .getNormalFont()
                                                      .copyWith(
                                                          color: Colors.white),
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis),
                                            ],
                                          ).paddingSymmetric(
                                              horizontal: 20, vertical: 10),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.all(12),
                                          height: Get.height * 0.34,
                                          width: Get.width * 0.8 - 26,
                                          child: commonFileImageWidget(
                                            c.rooms[index].roomImage,
                                            Get.height * 0.3,
                                            width: Get.width * 0.39,
                                            fit: BoxFit.cover,
                                          ).cornerRadiusWithClipRRect(16),
                                        ),
                                        Positioned(
                                            right: 11,
                                            bottom: Get.height * .17,
                                            child: ElevatedButton.icon(
                                                style: ElevatedButton.styleFrom(
                                                  shape:
                                                      const RoundedRectangleBorder(
                                                    borderRadius: BorderRadius
                                                        .only(
                                                            topLeft:
                                                                Radius.circular(
                                                                    30.0),
                                                            bottomLeft:
                                                                Radius.circular(
                                                                    30.0)),
                                                  ),
                                                ),
                                                onPressed: () {
                                                  showConfirmDialogCustom(
                                                      context,
                                                      title:
                                                          "delete_confirmation_question_text"
                                                              .tr,
                                                      dialogType:
                                                          DialogType.DELETE,
                                                      onAccept: (context) {
                                                    c.deleteRoomById(
                                                        c.rooms[index].id!);
                                                  },
                                                      negativeText: 'cancel'.tr,
                                                      positiveText:
                                                          'delete'.tr);
                                                },
                                                icon: const Icon(Icons.delete,
                                                    color: Colors.white),
                                                label: const Text(''))),
                                        Positioned(
                                            right: 11,
                                            bottom: Get.height * .25,
                                            child: ElevatedButton.icon(
                                                style: ElevatedButton.styleFrom(
                                                  shape:
                                                      const RoundedRectangleBorder(
                                                    borderRadius: BorderRadius
                                                        .only(
                                                            topLeft:
                                                                Radius.circular(
                                                                    30.0),
                                                            bottomLeft:
                                                                Radius.circular(
                                                                    30.0)),
                                                  ),
                                                ),
                                                onPressed: () {
                                                  showConfirmDialogCustom(
                                                      context,
                                                      cancelable: false,
                                                      title:
                                                          "edit_confirmation_question_text"
                                                              .tr,
                                                      dialogType:
                                                          DialogType.UPDATE,
                                                      onAccept: (context) {
                                                    Navigator.pop(context);
                                                    Get.toNamed(
                                                        RouteHelper
                                                            .getAddNewRoomRoute(),
                                                        arguments: {
                                                          "id": c
                                                              .rooms[index].id
                                                              .toString()
                                                        });
                                                  }, onCancel: (context) {
                                                    Navigator.pop(context);
                                                  },
                                                      negativeText: 'cancel'.tr,
                                                      positiveText: 'edit'.tr);
                                                },
                                                icon: const Icon(
                                                  Icons.edit,
                                                  color: Colors.white,
                                                ),
                                                label: const Text(''))),
                                      ],
                                    ),
                                    onTap: () {
                                      Get.toNamed(
                                          RouteHelper.getDeviceListRoute(),
                                          arguments: {
                                            'type_list': 'room',
                                            'room_id':
                                                c.rooms[index].id.toString()
                                          });
                                    },
                                  ).paddingSymmetric(
                                      horizontal: Dimensions.paddingSizeSmall);
                                }
                              },
                            ),
                          ),
                        ),
                        MyShowCase(
                            myKey: six,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.max,
                              children: [
                                Expanded(
                                  child: Text(
                                    'devices'.tr,
                                    style: Styles.instance.getTopHeaderFont(),
                                  ),
                                ),
                              ],
                            )
                                .paddingSymmetric(horizontal: 20)
                                .paddingOnly(top: 20, bottom: 0),
                            description: 'devices_desc'.tr),
                        ListView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          itemCount: c.deviceKind.length,
                          itemBuilder: (context, i) {
                            return MyTurkeyshCard(
                              myWidget: ListTile(
                                onTap: () {
                                  Get.toNamed(RouteHelper.getDeviceListRoute(),
                                      arguments: {
                                        'type_list': 'device_kind',
                                        'device_kind_id':
                                            c.deviceKind[i].id.toString()
                                      });
                                },
                                //trailing: Text(c.deviceKind[i].id.toString()),
                                title: Text(
                                  c.deviceKind[i].deviceKind.tr,
                                  style: Styles.instance.getHeaderFont(),
                                ),
                                subtitle: Text(
                                  (c.deviceKind[i].deviceKind + '_subtitle').tr,
                                  style: Styles.instance.getNormalFont(),
                                  textAlign: TextAlign.justify,
                                ),
                                /*leading: Icon(deserializeIcon(
                                jsonDecode(c.deviceKind[i].deviceKindIcon!))),*/
                              ),
                            );
                          },
                          scrollDirection: Axis.vertical,
                        )
                      ]),
                    )
                  ],
                ),
              );
            }));
    return widget;
  }
}
