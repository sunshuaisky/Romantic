import 'package:freezed_annotation/freezed_annotation.dart';
import 'user.dart';

part 'auth.freezed.dart';
part 'auth.g.dart';

@freezed
abstract class LoginResult with _$LoginResult {
  const factory LoginResult({required String token, required User user}) =
      _LoginResult;

  factory LoginResult.fromJson(Map<String, dynamic> json) =>
      _$LoginResultFromJson(json);
}

@freezed
abstract class PhoneLoginParams with _$PhoneLoginParams {
  const factory PhoneLoginParams({
    required String phone,
    required String code,
  }) = _PhoneLoginParams;

  factory PhoneLoginParams.fromJson(Map<String, dynamic> json) =>
      _$PhoneLoginParamsFromJson(json);
}
