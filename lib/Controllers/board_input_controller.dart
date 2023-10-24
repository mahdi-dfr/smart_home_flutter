import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:turkeysh_smart_home/Controllers/boards_list_controller.dart';
import 'package:turkeysh_smart_home/Helpers/database_helper.dart';
import 'package:turkeysh_smart_home/Helpers/setting_helper_repo.dart';
import 'package:turkeysh_smart_home/data/model/db_models/board_type_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/boards_model_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/device_entity.dart';

class BoardInputController extends GetxController {
  late TextEditingController boardNameTC;
  late TextEditingController boardUniqueIDTC;
  bool edited = false;
  int boardTypeId = 0;
  int? gsmInput;
  int? wifiInput;
  List<BoardTypeEntity> boardTypes = [];
  late int boardId;
  List<BoardsModelEntity> gsmBoards = [];
  List<BoardsModelEntity> wifiBoards = [];

  Future<bool> insertBoard() async {
    DatabaseHelper db = DatabaseHelper.instance;
    int result = await db.insertBoards(
        boardNameTC.text, boardTypeId, gsmInput, wifiInput);
    update();
    if (result > 0) {
      BoardsListController boardsListController =
          Get.find<BoardsListController>();
      boardsListController.getActiveBoards();
    }
    return result > 0;
  }

  void init() {
    boardId = int.parse(Get.arguments['id']);
    if (boardId != 0) {
      DatabaseHelper.instance.getBoardById(boardId).then((value) async {
        boardNameTC.text = value!.boardName;
        boardUniqueIDTC.text = value.uniqueID.toString();
        boardTypeId = value.boardType!;
        gsmInput = value.smsControllerBoardId;
        update();
      });
    }
  }

  getActiveBoardType() async {
    DatabaseHelper.instance.getActiveBoardTypes().then((value) {
      boardTypes = value;
      update();
    });
  }

  getActiveGSMBoards() async {
    SettingHelperRepo.instance.getGSMBoards().then((value) {
      if (value != null) {
        gsmBoards = value;
        update();
      }
    });
  }

  getActiveWifiBoards() async {
    SettingHelperRepo.instance.getWifiBoards().then((value) {
      if (value != null) {
        wifiBoards = value;
        update();
      }
    });
  }

  bool checkInputs() {
    if (boardNameTC.text.isEmpty || boardTypeId == 0) {
      return false;
    } else {
      BoardTypeEntity boardType = boardTypes
          .where((element) => element.id == boardTypeId)
          .toList()
          .first;
      if (boardType.boardTypeInput == 0) {
        if (wifiInput == null && gsmInput == null) {
          return false;
        }
      }
    }
    return true;
  }

  Future<bool> insertOrEditBoard() async {
    if (boardId == 0) {
      return await insertBoard();
    } else {
      if (kDebugMode) {
        print('boardId:$boardId');
      }
      //showCustomSnackBar('here');
      return await updateBoard();
    }
  }

  Future<bool> updateBoard() async {
    DatabaseHelper db = DatabaseHelper.instance;
    BoardsModelEntity? boardModel = await db.getBoardById(boardId);
    //debugPrint('board model:' + boardModel!.toJson().toString());
    if (kDebugMode) {
      print('edited:$edited');
    }
    if (!edited) {
      return true;
    }
    if (boardModel!.boardName != boardNameTC.text ||
        boardModel.smsControllerBoardId != gsmInput ||
        boardModel.wifiControllerBoardId != wifiInput) {
      //debugPrint('im here');
      List<DeviceModelEntity> devicesOfBoard =
          await db.getActiveDevicesOfBoard(boardId);
      //debugPrint('device_empty');
      int result = await db.updateBoardById(
          boardId, boardNameTC.text, boardTypeId, gsmInput, wifiInput);
      update();
      BoardsListController boardsListController =
          Get.find<BoardsListController>();
      boardsListController.getActiveBoards();
      return result > 0;
    }
    return true;
  }

  @override
  void onInit() {
    super.onInit();
    boardNameTC = TextEditingController();
    getActiveBoardType();
    getActiveGSMBoards();
    getActiveWifiBoards();
    update();
  }

  void updateBoarderTypeId(int value) {
    edited = true;
    boardTypeId = value;
    update();
  }

  @override
  void dispose() {
    boardNameTC.dispose();
    super.dispose();
  }
}
