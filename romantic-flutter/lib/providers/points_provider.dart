import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/points.dart';
import '../services/points_service.dart';

class PointsNotifier extends StateNotifier<PointsBalance> {
  final PointsService _pointsService = PointsService();

  PointsNotifier() : super(const PointsBalance());

  /// 获取积分余额
  Future<PointsBalance> fetchBalance() async {
    final balance = await _pointsService.getBalance();
    state = balance;
    return balance;
  }

  /// 获取情侣积分排行
  Future<List<PointsRanking>> fetchRanking() async {
    return _pointsService.getRanking();
  }

  /// 清除
  void clear() {
    state = const PointsBalance();
  }
}

final pointsProvider = StateNotifierProvider<PointsNotifier, PointsBalance>((
  ref,
) {
  return PointsNotifier();
});
