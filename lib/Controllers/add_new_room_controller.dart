import 'dart:io' as io;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:turkeysh_smart_home/Controllers/home_controller.dart';
import 'package:turkeysh_smart_home/Helpers/database_helper.dart';
import 'package:turkeysh_smart_home/Utils/common_functions.dart';
import 'package:turkeysh_smart_home/data/model/db_models/room_model_entity.dart';

class AddNewRoomController extends GetxController {
  TextEditingController? textEditingController;
  PermissionStatus? readWriteStoragePermissionStatus;
  XFile? imageSelected;
  bool edited = false;
  ImagePicker? _imagePicker;
  int roomId = 0;

  ImagePicker? get imagePicker => _imagePicker;

  Future getImageFromCam() async {
    edited = true;
    // for camera
    var image = await _imagePicker!.pickImage(source: ImageSource.camera);
    imageSelected = image;
    update();
  }

  Future getImageFromGallery() async {
    edited = true;
    // for gallery
    var image = await _imagePicker!.pickImage(source: ImageSource.gallery);
    imageSelected = image;
    update();
  }

  Future<bool> insertRoom() async {
    readWriteStoragePermissionStatus = await Permission.storage.status;
    if (readWriteStoragePermissionStatus != PermissionStatus.granted) {
      if (await Permission.speech.isPermanentlyDenied) {
        // The user opted to never again see the permission request dialog for this
        // app. The only way to change the permission's status now is to let the
        // user manually enable it in the system settings.
        openAppSettings();
      } else {
        PermissionStatus permissionStatus = await Permission.storage.request();
        readWriteStoragePermissionStatus = permissionStatus;
        if (readWriteStoragePermissionStatus == PermissionStatus.granted) {
          String path = await getApplicationDocumentsDirectory()
              .then((value) => value.path);
          path = '$path/rooms';
          final String fileName = CommonFunctions.getRandomString(8);
          final String ext = p.extension(imageSelected!.path);
// copy the file to a new path
          bool value = await io.Directory(path).exists();
          if (value) {
            await io.File(imageSelected!.path).copy('$path/$fileName$ext');
            DatabaseHelper db = DatabaseHelper.instance;
            await db.insertRoom(textEditingController!.text, fileName + ext);
            update();
            HomeController homeController = Get.find<HomeController>();
            homeController.getActiveRooms();
            return true;
          } else {
            await io.Directory(path).create();
            await io.File(imageSelected!.path).copy('$path/$fileName$ext');
            DatabaseHelper db = DatabaseHelper.instance;
            await db.insertRoom(textEditingController!.text, fileName + ext);
            update();
            HomeController homeController = Get.find<HomeController>();
            homeController.getActiveRooms();
            return true;
          }
        }
        update();
      }
      return false;
    } else {
      String path =
          await getApplicationDocumentsDirectory().then((value) => value.path);
      path = '$path/rooms';
      final String fileName = CommonFunctions.getRandomString(8);
      final String ext = p.extension(imageSelected!.path);
// copy the file to a new path
      bool value = await io.Directory(path).exists();
      if (value) {
        await io.File(imageSelected!.path).copy('$path/$fileName$ext');
        await DatabaseHelper.instance
            .insertRoom(textEditingController!.text, fileName + ext);
        update();
        HomeController homeController = Get.find<HomeController>();
        homeController.getActiveRooms();
        return true;
      } else {
        await io.Directory(path).create();
        await io.File(imageSelected!.path).copy('$path/$fileName$ext');
        DatabaseHelper db = DatabaseHelper.instance;
        await db.insertRoom(textEditingController!.text, fileName + ext);
        update();
        HomeController homeController = Get.find<HomeController>();
        homeController.getActiveRooms();
        return true;
      }
    }
  }

  Future<bool> updateRoom() async {
    DatabaseHelper db = DatabaseHelper.instance;
    RoomModelEntity? roomModel = await db.getRoomById(roomId);
    if (!edited) {
      return false;
    }
    if (kDebugMode) {
      print('roomImage:${roomModel!.roomImage!}');
      print('ImageSelected:${p.basename(imageSelected!.path)}');
    }
    if (roomModel!.roomImage != p.basename(imageSelected!.path)) {
      //TODO delete old file copy new file and update db
      readWriteStoragePermissionStatus = await Permission.storage.status;
      if (readWriteStoragePermissionStatus != PermissionStatus.granted) {
        if (await Permission.speech.isPermanentlyDenied) {
          // The user opted to never again see the permission request dialog for this
          // app. The only way to change the permission's status now is to let the
          // user manually enable it in the system settings.
          openAppSettings();
        } else {
          PermissionStatus permissionStatus =
              await Permission.storage.request();
          readWriteStoragePermissionStatus = permissionStatus;
          update();
        }
        return false;
      } else {
        String path = await getApplicationDocumentsDirectory()
            .then((value) => value.path);
        path = '$path/rooms';
        final String fileName = CommonFunctions.getRandomString(8);
        final String ext = p.extension(imageSelected!.path);
// copy the file to a new path
        bool value = await io.Directory(path).exists();
        if (value) {
          await io.File(imageSelected!.path).copy('$path/$fileName$ext');
          if (kDebugMode) {
            print('imageSelectedPath:${imageSelected!.path}');
            print('path delete: $path/$fileName$ext');
          }
          await io.File('$path/${roomModel.roomImage!}').delete();
          DatabaseHelper db = DatabaseHelper.instance;
          await db.updateRoomById(
              roomId, textEditingController!.text, fileName + ext);
          update();
          HomeController homeController = Get.find<HomeController>();
          homeController.getActiveRooms();
          return true;
        } else {
          await io.Directory(path).create();
          await io.File(imageSelected!.path).copy('$path/$fileName$ext');
          await io.File('$path/${roomModel.roomImage}').delete();
          DatabaseHelper db = DatabaseHelper.instance;
          await db.updateRoomById(
              roomId, textEditingController!.text, fileName + ext);
          update();
          HomeController homeController = Get.find<HomeController>();
          homeController.getActiveRooms();
          return true;
        }
      }
    } else {
      //TODO only update DB data
      int roomUpdt = await db.updateRoomById(
          roomId, textEditingController!.text, p.basename(imageSelected!.path));
      update();
      HomeController homeController = Get.find<HomeController>();
      homeController.getActiveRooms();
      return roomUpdt > 0;
    }
  }

  Future<bool> insertOrEditRoom() async {
    if (roomId == 0) {
      return await insertRoom();
    } else {
      //showCustomSnackBar('hereee');
      return await updateRoom();
    }
  }

  void init() {
    roomId = int.parse(Get.arguments['id']);
    if (roomId != 0) {
      DatabaseHelper.instance.getRoomById(roomId).then((value) async {
        textEditingController!.text = value!.roomName;
        io.Directory pathDir = await getApplicationDocumentsDirectory();
        imageSelected = XFile('${pathDir.path}/rooms/${value.roomImage}');
        update();
      });
    }
  }

  @override
  void onInit() {
    textEditingController = TextEditingController();
    _imagePicker = ImagePicker();
    Permission.storage.status.then((value) {
      readWriteStoragePermissionStatus = value;
    });
    // TODO: implement onInit
    super.onInit();
  }

  @override
  void dispose() {
    textEditingController?.dispose();
    super.dispose();
  }
}
