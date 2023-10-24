import 'dart:convert';

/// id : 1
/// unique_id : 1
/// board_gsm : "ready"
/// phone_number : "ready"
/// sms_content : "ready"
/// query_txt : "ready"
/// send : true
/// time_send : 232
/// callback : true
/// time_callback : 3232
/// run_query : true
/// time_query : 23232
/// created_at : 1
/// updated_at : 1
SmsEntity smsEntityFromJson(String str) => SmsEntity.fromJson(json.decode(str));

String smsEntityToJson(SmsEntity data) => json.encode(data.toJson());

class SmsEntity {
  SmsEntity({
    this.id,
    this.uniqueId,
    this.boardGsm,
    this.phoneNumber,
    this.smsContent,
    this.queryTxt,
    this.send,
    this.timeSend,
    this.callback,
    this.active,
    this.timeCallback,
    this.runQuery,
    this.timeQuery,
    this.createdAt,
    this.updatedAt,
  });

  SmsEntity.fromJson(dynamic json) {
    id = json['id'];
    uniqueId = json['unique_id'];
    boardGsm = json['board_gsm'];
    phoneNumber = json['phone_number'];
    smsContent = json['sms_content'];
    queryTxt = json['query_txt'] != null
        ? jsonDecode(json['query_txt']).cast<String>()
        : [];
    send = json['send'] != 0;
    timeSend = json['time_send'];
    callback = json['callback'] != 0;
    active = json['active'] != 0;
    timeCallback = json['time_callback'];
    runQuery = json['run_query'] != 0;
    timeQuery = json['time_query'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  int? id;
  int? uniqueId;
  String? boardGsm;
  String? phoneNumber;
  String? smsContent;
  List<String>? queryTxt;
  bool? send;
  int? timeSend;
  bool? callback;
  int? timeCallback;
  bool? runQuery;
  int? timeQuery;
  int? createdAt;
  int? updatedAt;
  bool? active;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = id;
    map['unique_id'] = uniqueId;
    map['board_gsm'] = boardGsm;
    map['phone_number'] = phoneNumber;
    map['sms_content'] = smsContent;
    map['query_txt'] = jsonEncode(queryTxt);
    map['send'] = send ?? false ? 1 : 0;
    map['time_send'] = timeSend;
    map['callback'] = callback ?? false ? 1 : 0;
    map['time_callback'] = timeCallback;
    map['run_query'] = runQuery ?? false ? 1 : 0;
    map['time_query'] = timeQuery;
    map['created_at'] = createdAt;
    map['updated_at'] = updatedAt;
    map['active'] = active ?? false ? 1 : 0;
    return map;
  }
}
