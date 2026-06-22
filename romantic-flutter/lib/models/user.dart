import 'package:freezed_annotation/freezed_annotation.dart';

part 'user.freezed.dart';
part 'user.g.dart';

@freezed
abstract class User with _$User {
  const factory User({
    required String id,
    @Default('') String nickname,
    @Default('') String avatar,
    @Default('unknown') String gender,
    String? birthday,
    String? signature,
    String? phone,
  }) = _User;

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
}

@freezed
abstract class UpdateUserParams with _$UpdateUserParams {
  const factory UpdateUserParams({
    String? nickname,
    String? avatar,
    String? gender,
    String? birthday,
    String? signature,
  }) = _UpdateUserParams;

  factory UpdateUserParams.fromJson(Map<String, dynamic> json) =>
      _$UpdateUserParamsFromJson(json);
}
