class DeviceModelEntity {
  int? id;
  String deviceName = 'new Device';
  int? roomId;
  String? lastState;
  int deviceKindId = 0;
  int? deviceKindIdId;
  int? createdAt;
  int? updatedAt;
  bool? active;

  DeviceModelEntity(
      {this.roomId,
      required this.deviceName,
      this.lastState,
      required this.deviceKindId,
      this.deviceKindIdId,
      this.id,
      this.active,
      this.createdAt,
      this.updatedAt});

  DeviceModelEntity.fromJson(Map<String, dynamic> json) {
    roomId = json['room_id'];
    deviceName = json['device_name'];
    lastState = json['last_state'];
    deviceKindId = json['device_kind_id'];
    deviceKindIdId = json['device_kind_id_id'];
    id = json['id'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    active = json['active'] != 0;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['room_id'] = roomId;
    data['device_name'] = deviceName;
    data['last_state'] = lastState;
    data['device_kind_id'] = deviceKindId;
    data['device_kind_id_id'] = deviceKindIdId;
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
