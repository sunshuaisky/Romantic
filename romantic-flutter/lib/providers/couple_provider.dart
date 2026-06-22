import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/couple.dart';
import '../services/couple_service.dart';

class CoupleNotifier extends StateNotifier<CoupleInfo?> {
  final CoupleService _coupleService = CoupleService();

  CoupleNotifier() : super(null);

  bool get isBound => state != null;
  String get partnerId => state?.partnerId ?? '';
  String get coupleId => state?.coupleId ?? '';

  /// 获取情侣信息
  Future<CoupleInfo?> fetchCoupleInfo() async {
    final info = await _coupleService.getCoupleInfo();
    state = info;
    return info;
  }

  /// 生成邀请码
  Future<InviteResult> generateInvite() async {
    return _coupleService.generateInvite();
  }

  /// 绑定情侣
  Future<CoupleInfo> bind(String inviteCode) async {
    final info = await _coupleService.bind(inviteCode);
    state = info;
    return info;
  }

  /// 解除绑定
  Future<void> unbind() async {
    await _coupleService.unbind();
    state = null;
  }

  /// 更新纪念日
  Future<CoupleInfo> updateAnniversary(String anniversary) async {
    final info = await _coupleService.updateCoupleInfo(
      anniversary: anniversary,
    );
    state = info;
    return info;
  }

  /// 清除
  void clear() {
    state = null;
  }
}

final coupleProvider = StateNotifierProvider<CoupleNotifier, CoupleInfo?>((
  ref,
) {
  return CoupleNotifier();
});
