import 'package:freezed_annotation/freezed_annotation.dart';

part 'points.freezed.dart';
part 'points.g.dart';

enum PointsType { earn, spend, refund }

enum PointsSource {
  @JsonValue('task_reward')
  taskReward,
  @JsonValue('gift_exchange')
  giftExchange,
  @JsonValue('system_grant')
  systemGrant,
  @JsonValue('manual_adjust')
  manualAdjust,
}

@freezed
abstract class PointsBalance with _$PointsBalance {
  const factory PointsBalance({
    @Default(0) int balance,
    @Default(0) int totalEarned,
    @Default(0) int totalSpent,
  }) = _PointsBalance;

  factory PointsBalance.fromJson(Map<String, dynamic> json) =>
      _$PointsBalanceFromJson(json);
}

@freezed
abstract class PointsRecord with _$PointsRecord {
  const factory PointsRecord({
    required String id,
    required String userId,
    required String coupleId,
    required PointsType type,
    required PointsSource source,
    required int amount,
    required int balanceAfter,
    String? referenceId,
    @Default('') String remark,
    required String createdAt,
  }) = _PointsRecord;

  factory PointsRecord.fromJson(Map<String, dynamic> json) =>
      _$PointsRecordFromJson(json);
}

@freezed
abstract class PointsRanking with _$PointsRanking {
  const factory PointsRanking({
    required String userId,
    @Default(0) int balance,
    @Default(0) int totalEarned,
    @Default(0) int totalSpent,
  }) = _PointsRanking;

  factory PointsRanking.fromJson(Map<String, dynamic> json) =>
      _$PointsRankingFromJson(json);
}

@freezed
abstract class QueryPointsParams with _$QueryPointsParams {
  const factory QueryPointsParams({
    int? page,
    int? pageSize,
    PointsType? type,
    PointsSource? source,
  }) = _QueryPointsParams;

  factory QueryPointsParams.fromJson(Map<String, dynamic> json) =>
      _$QueryPointsParamsFromJson(json);
}
