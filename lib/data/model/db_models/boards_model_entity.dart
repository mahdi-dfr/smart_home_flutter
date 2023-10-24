class BoardsModelEntity {
  String boardName = 'New Board';
  int? id;
  int? boardType;
  int? uniqueID;
  int? smsControllerBoardId;
  int? wifiControllerBoardId;
  int? createdAt;
  int? updatedAt;
  bool? active;

  BoardsModelEntity(
      {required this.boardName,
      this.id,
      this.uniqueID,
      this.boardType,
      this.active,
      this.smsControllerBoardId,
      this.wifiControllerBoardId,
      this.createdAt,
      this.updatedAt});

  BoardsModelEntity.fromJson(Map<String, dynamic> json) {
    boardName = json['board_name'];
    id = json['id'];
    boardType = json['board_type'];
    uniqueID = json['unique_id'];
    createdAt = json['created_at'];
    smsControllerBoardId = json['sms_controller_board_id'];
    wifiControllerBoardId = json['wifi_controller_board_id'];
    updatedAt = json['updated_at'];
    active = json['active'] != 0;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['board_name'] = boardName;
    data['board_type'] = boardType;
    data['id'] = id;
    data['sms_controller_board_id'] = smsControllerBoardId;
    data['wifi_controller_board_id'] = wifiControllerBoardId;
    data['unique_id'] = uniqueID;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['active'] = active! ? 1 : 0;
    return data;
  }
}
