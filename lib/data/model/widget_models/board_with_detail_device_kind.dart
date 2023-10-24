import 'package:turkeysh_smart_home/data/model/db_models/boards_model_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/dimmer_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/motion_detector_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/relay_1_time_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/relay_3_time_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/sensor_detection_entity.dart';
import 'package:turkeysh_smart_home/data/model/db_models/sensor_setter_entity.dart';

class BoardWithFullDetails {
  BoardsModelEntity? mainBoard;
  List<MotionDetectorEntity>? motionDetectors;
  List<SensorDetectionEntity>? tempDetects;
  List<SensorDetectionEntity>? gasSensors;
  List<SensorDetectionEntity>? humidSensors;
  List<SensorDetectionEntity>? soilSensors;
  List<SensorSetterEntity>? tempSetters;
  List<DimmerEntity>? dimmers;
  List<Relay1TimeEntity>? relay1Times;
  List<Relay3TimeEntity>? relay3Times;

  BoardWithFullDetails(
      {this.mainBoard,
      this.dimmers,
      this.motionDetectors,
      this.relay1Times,
      this.relay3Times,
      this.tempDetects,
      this.gasSensors,
      this.humidSensors,
      this.soilSensors,
      this.tempSetters});
}
