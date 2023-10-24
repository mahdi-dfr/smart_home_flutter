import 'dart:convert';

/// name : "ali"
/// email : "m@yahoo.com"
/// password : "233k29(@(@"
/// phone : "09125464363"
/// address : "ad"
/// password-confirm : "1221213123"
/// type : 1
SignUpBody signUpBodyFromJson(String str) =>
    SignUpBody.fromJson(json.decode(str));

String signUpBodyToJson(SignUpBody data) => json.encode(data.toJson());

class SignUpBody {
  SignUpBody({
    this.name,
    this.email,
    this.password,
    this.phone,
    this.address,
    this.passwordConfirm,
    this.type,
  });

  SignUpBody.fromJson(dynamic json) {
    name = json['name'];
    email = json['email'];
    password = json['password'];
    phone = json['phone'];
    address = json['address'];
    passwordConfirm = json['password_confirmation'];
    type = json['type'];
  }

  String? name;
  String? email;
  String? password;
  String? phone;
  String? address;
  String? passwordConfirm;
  int? type;

  SignUpBody copyWith({
    String? name,
    String? email,
    String? password,
    String? phone,
    String? address,
    String? passwordConfirm,
    int? type,
  }) =>
      SignUpBody(
        name: name ?? this.name,
        email: email ?? this.email,
        password: password ?? this.password,
        phone: phone ?? this.phone,
        address: address ?? this.address,
        passwordConfirm: passwordConfirm ?? this.passwordConfirm,
        type: type ?? this.type,
      );

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['name'] = name;
    map['email'] = email;
    map['password'] = password;
    map['phone'] = phone;
    map['address'] = address;
    map['password_confirmation'] = passwordConfirm;
    map['type'] = type;
    return map;
  }
}
