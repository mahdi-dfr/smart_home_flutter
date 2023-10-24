class RoomModelEntity {
  String roomName = 'NoName';
  String? roomImage;
  int? id;
  int? createdAt;
  int? updatedAt;
  bool? active;

  RoomModelEntity(
      {required this.roomName,
      this.roomImage,
      this.id,
      this.active,
      this.createdAt,
      this.updatedAt});

  RoomModelEntity.fromJson(Map<String, dynamic> json) {
    roomName = json['room_name'];
    roomImage = json['room_image'];
    id = json['id'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    active = json['active'] != 0;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['room_name'] = roomName;
    data['room_image'] = roomImage;
    data['id'] = id;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    if (active!) {
      data['active'] = 1;
    } else {
      data['active'] = 0;
    }
    return data;
  }
}
