class DeviceKindEntity {
  String deviceKind = 'OnOff';
  String? deviceKindIcon;
  String? deviceKindTblName;
  bool? output;
  int? id;
  int? createdAt;
  int? updatedAt;
  bool? active;

  DeviceKindEntity(
      {required this.deviceKind,
      this.id,
      this.deviceKindIcon,
      this.output,
      this.deviceKindTblName,
      this.active,
      this.createdAt,
      this.updatedAt});

  DeviceKindEntity.fromJson(Map<String, dynamic> json) {
    deviceKind = json['device_kind'];
    id = json['id'];
    output = json['output'] != 0;
    deviceKindIcon = json['device_kind_icon'];
    deviceKindTblName = json['device_kind_tbl_name'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    active = json['active'] != 0;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['device_kind_icon'] = deviceKindIcon;
    data['device_kind'] = deviceKind;
    data['device_kind_tbl_name'] = deviceKindTblName;
    data['id'] = id;
    data['output'] = output! ? 1 : 0;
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
