import 'package:intl_phone_field/phone_number.dart';

class MyPhoneNumber implements PhoneNumber {
  @override
  late String countryCode;
  @override
  late String countryISOCode;
  @override
  late String number;

  MyPhoneNumber(
      {required this.number,
      required this.countryISOCode,
      required this.countryCode});

  @override
  String get completeNumber {
    return countryCode + number;
  }

  @override
  String toString() =>
      'PhoneNumber(countryISOCode: $countryISOCode, countryCode: $countryCode, number: $number)';

  MyPhoneNumber.fromJson(dynamic json) {
    countryCode = json['country_code'];
    countryISOCode = json['iso_country_code'];
    number = json['number'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {};
    json['country_code'] = countryCode;
    json['iso_country_code'] = countryISOCode;
    json['number'] = number;
    return json;
  }

  MyPhoneNumber.fromPhoneNumber(PhoneNumber phoneNumber) {
    number = phoneNumber.number;
    countryCode = phoneNumber.countryCode;
    countryISOCode = phoneNumber.countryISOCode;
  }
}
