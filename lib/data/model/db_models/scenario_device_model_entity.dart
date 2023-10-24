class ScenarioDeviceModelEntity {
  int? deviceId;
  int? updatedAt;
  int? createdAt;
  int? id;
  int? scenarioId;
  String? status;
  bool? active;

  ScenarioDeviceModelEntity(
      {this.deviceId,
      this.updatedAt,
      this.createdAt,
      this.id,
      this.scenarioId,
      this.status,
      this.active});

  ScenarioDeviceModelEntity.fromJson(Map<String, dynamic> json) {
    deviceId = json['device_id'];
    updatedAt = json['updated_at'];
    createdAt = json['created_at'];
    id = json['id'];
    scenarioId = json['scenario_id'];
    status = json['status'];
    active = json['active'] != 0;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['device_id'] = deviceId;
    data['updated_at'] = updatedAt;
    data['created_at'] = createdAt;
    data['id'] = id;
    data['scenario_id'] = scenarioId;
    data['status'] = status;
    data['active'] = active! ? 1 : 0;
    return data;
  }
}
