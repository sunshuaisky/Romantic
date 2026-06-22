import 'package:freezed_annotation/freezed_annotation.dart';

part 'page_result.freezed.dart';
part 'page_result.g.dart';

@Freezed(genericArgumentFactories: true)
abstract class PageResult<T> with _$PageResult<T> {
  const factory PageResult({
    @Default([]) List<T> list,
    @Default(0) int total,
    @Default(1) int page,
    @Default(10) int pageSize,
  }) = _PageResult<T>;

  factory PageResult.fromJson(
    Map<String, dynamic> json,
    T Function(Object?) fromJsonT,
  ) => _$PageResultFromJson(json, fromJsonT);
}
