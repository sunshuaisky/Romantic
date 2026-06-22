// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LoginResult _$LoginResultFromJson(Map<String, dynamic> json) => _LoginResult(
  token: json['token'] as String,
  user: User.fromJson(json['user'] as Map<String, dynamic>),
);

Map<String, dynamic> _$LoginResultToJson(_LoginResult instance) =>
    <String, dynamic>{'token': instance.token, 'user': instance.user};

_PhoneLoginParams _$PhoneLoginParamsFromJson(Map<String, dynamic> json) =>
    _PhoneLoginParams(
      phone: json['phone'] as String,
      code: json['code'] as String,
    );

Map<String, dynamic> _$PhoneLoginParamsToJson(_PhoneLoginParams instance) =>
    <String, dynamic>{'phone': instance.phone, 'code': instance.code};
