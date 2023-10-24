import 'dart:convert';

/// id : 1
/// board_type_id : 1
/// device_kind_id : 2
/// num_kind : 2
/// created_at : 2
/// updated_at : 2
/// active : true
BoardTypeDetailEntity boardTypeDetailEntityFromJson(String str) =>
    BoardTypeDetailEntity.fromJson(json.decode(str));

String boardTypeDetailEntityToJson(BoardTypeDetailEntity data) =>
    json.encode(data.toJson());

class BoardTypeDetailEntity {
  BoardTypeDetailEntity({
    int? id,
    int? boardTypeId,
    int? deviceKindId,
    int? numKind,
    int? createdAt,
    int? updatedAt,
    bool? active,
  }) {
    _id = id;
    _boardTypeId = boardTypeId;
    _deviceKindId = deviceKindId;
    _numKind = numKind;
    _createdAt = createdAt;
    _updatedAt = updatedAt;
    _active = active;
  }

  BoardTypeDetailEntity.fromJson(dynamic json) {
    _id = json['id'];
    _boardTypeId = json['board_type_id'];
    _deviceKindId = json['device_kind_id'];
    _numKind = json['num_kind'];
    _createdAt = json['created_at'];
    _updatedAt = json['updated_at'];
    _active = json['active'] != 0;
  }

  int? _id;
  int? _boardTypeId;
  int? _deviceKindId;
  int? _numKind;
  int? _createdAt;
  int? _updatedAt;
  bool? _active;

  int? get id => _id;

  int? get boardTypeId => _boardTypeId;

  int? get deviceKindId => _deviceKindId;

  int? get numKind => _numKind;

  int? get createdAt => _createdAt;

  int? get updatedAt => _updatedAt;

  bool? get active => _active;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = _id;
    map['board_type_id'] = _boardTypeId;
    map['device_kind_id'] = _deviceKindId;
    map['num_kind'] = _numKind;
    map['created_at'] = _createdAt;
    map['updated_at'] = _updatedAt;
    map['active'] = _active! ? 1 : 0;
    return map;
  }
}
