class ScenarioModelEntity {
  int? updatedAt;
  String scenarioName = 'New Scenario';
  int? createdAt;
  bool? active;
  int? id;

  ScenarioModelEntity(
      {this.updatedAt,
      required this.scenarioName,
      this.createdAt,
      this.active,
      this.id});

  ScenarioModelEntity.fromJson(Map<String, dynamic> json) {
    updatedAt = json['updated_at'];
    scenarioName = json['scenario_name'];
    createdAt = json['created_at'];
    active = json['active'] != 0;
    id = json['id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['updated_at'] = updatedAt;
    data['scenario_name'] = scenarioName;
    data['created_at'] = createdAt;
    if (active!) {
      data['active'] = 1;
    } else {
      data['active'] = 0;
    }
    data['id'] = id;
    return data;
  }
}
