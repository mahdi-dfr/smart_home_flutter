import 'package:get/get.dart';
import 'package:turkeysh_smart_home/Helpers/database_helper.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/board_with_detail_device_kind.dart';

class BoardDetailsController extends GetxController {
  late BoardWithFullDetails boardDetails;
  int boardId = 0;
  bool loading = true;

  void init() {
    boardId = int.parse(Get.arguments['id']);
    if (boardId != 0) {
      getBoardFull(boardId);
    }
  }

  Future<void> getBoardFull(int boardId) async {
    DatabaseHelper.instance.getBoardWithFullDetail(boardId).then((value) {
      boardDetails = value;
      loading = false;
      update();
    });
  }
}
