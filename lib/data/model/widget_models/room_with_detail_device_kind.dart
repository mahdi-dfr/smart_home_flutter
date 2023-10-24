import 'package:turkeysh_smart_home/data/model/widget_models/dimmer_with_device.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/motion_detector_with_device.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/relay_1_time_with_device.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/relay_3_time_with_device.dart';
import 'package:turkeysh_smart_home/data/model/widget_models/sensor_detector_with_device.dart';
import '../db_models/room_model_entity.dart';

class RoomWithFullDetailsDeviceKind {
  RoomModelEntity? room;
  List<MotionDetectorWithDevice>? motionDetectors;
  List<DimmerWithDevice>? dimmers;
  List<Relay1TimeWithDevice>? relay1Times;
  List<Relay3TimeWithDevice>? relay3Times;
  List<SensorDetectorWithDevice>? tempDetects;
  List<SensorDetectorWithDevice>? gasSensors;
  List<SensorDetectorWithDevice>? humidSensors;
  List<SensorDetectorWithDevice>? soilSensors;

  RoomWithFullDetailsDeviceKind(
      {this.room,
      this.dimmers,
      this.motionDetectors,
      this.gasSensors,
      this.soilSensors,
      this.humidSensors,
      this.relay1Times,
      this.relay3Times,
      this.tempDetects});
}
