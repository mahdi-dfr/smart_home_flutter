import 'dart:convert';

/// id : 1
/// board_type_name : "board1"
/// board_type_input : 1
/// board_type_code:'A'
/// created_at : 3
/// updated_at : 5
/// active : true
BoardTypeEntity boardTypeEntityFromJson(String str) =>
    BoardTypeEntity.fromJson(json.decode(str));

String boardTypeEntityToJson(BoardTypeEntity data) =>
    json.encode(data.toJson());

class BoardTypeEntity {
  BoardTypeEntity({
    int? id,
    String? boardTypeName,
    String? boardTypeCode,
    int? boardTypeInput,
    int? createdAt,
    int? updatedAt,
    bool? active,
  }) {
    _id = id;
    _boardTypeName = boardTypeName;
    _boardTypeCode = boardTypeCode;
    _boardTypeInput = boardTypeInput;
    _createdAt = createdAt;
    _updatedAt = updatedAt;
    _active = active;
  }

  BoardTypeEntity.fromJson(dynamic json) {
    _id = json['id'];
    _boardTypeName = json['board_type_name'];
    _boardTypeCode = json['board_type_code'];
    _boardTypeInput = json['board_type_input'];
    _createdAt = json['created_at'];
    _updatedAt = json['updated_at'];
    _active = json['active'] != 0;
  }

  int? _id;
  String? _boardTypeName;
  String? _boardTypeCode;
  int? _boardTypeInput;
  int? _createdAt;
  int? _updatedAt;
  bool? _active;

  int? get id => _id;

  String? get boardTypeName => _boardTypeName;

  String? get boardTypeCode => _boardTypeCode;

  int? get boardTypeInput => _boardTypeInput;

  int? get createdAt => _createdAt;

  int? get updatedAt => _updatedAt;

  bool? get active => _active;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = _id;
    map['board_type_name'] = _boardTypeName;
    map['board_type_code'] = _boardTypeCode;
    map['board_type_input'] = _boardTypeInput;
    map['created_at'] = _createdAt;
    map['updated_at'] = _updatedAt;
    map['active'] = _active! ? 1 : 0;
    return map;
  }
}
