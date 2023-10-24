import 'package:turkeysh_smart_home/data/model/db_models/board_type_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/boards_model_entity.dart';

class BoardWithBoardType {
  BoardsModelEntity boardsModelEntity;
  BoardTypeEntity? boardTypeEntity;

  BoardWithBoardType({required this.boardsModelEntity, this.boardTypeEntity});
}
