import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/app_config.dart';
import '../../models/gift.dart';
import '../../models/page_result.dart';
import '../../providers/points_provider.dart';
import '../../providers/user_provider.dart';
import '../../services/gift_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/app_page.dart';
import '../../widgets/content_state.dart';
import '../../widgets/romantic_button.dart';
import '../../widgets/romantic_card.dart';

class GiftDetailScreen extends ConsumerStatefulWidget {
  final String giftId;
  const GiftDetailScreen({super.key, required this.giftId});

  @override
  ConsumerState<GiftDetailScreen> createState() => _GiftDetailScreenState();
}

class _GiftDetailScreenState extends ConsumerState<GiftDetailScreen> {
  final _service = GiftService();
  final _locks = <String>{};
  Gift? _gift;
  List<GiftExchange> _exchangeActions = [];
  bool _loading = false;
  String? _error;
  String? _exchangeError;
  bool _balanceLoading = false;
  bool _balanceKnown = false;
  String? _balanceError;
  int _balance = 0;
  int _generation = 0;
  int _balanceGeneration = 0;
  Future<void>? _balanceInFlight;
  String? _lastUserId;

  @override
  void initState() {
    super.initState();
    _lastUserId = ref.read(userProvider)?.id;
    Future.microtask(_refresh);
  }

  String? get _userId => ref.read(userProvider)?.id;
  bool get _isCreator => _userId != null && _gift?.creatorId == _userId;
  bool get _balanceAvailable => _balanceKnown && _balanceError == null;

  Future<void> _refresh() async {
    if (!mounted) return;
    final generation = ++_generation;
    setState(() {
      _loading = true;
      _error = null;
      _exchangeError = null;
    });
    try {
      final gift = await _service.getGiftDetail(widget.giftId);
      await _loadBalance(generation: generation, force: true);
      if (!mounted || generation != _generation) return;
      setState(() => _gift = gift);
      await _loadExchangeActions(generation: generation);
    } catch (_) {
      if (mounted && generation == _generation) {
        setState(() => _error = '礼物详情暂时无法加载');
      }
    } finally {
      if (mounted && generation == _generation) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _loadExchangeActions({int? generation}) async {
    final request = generation ?? _generation;
    try {
      final results = await Future.wait([
        _boundedActions(_service.getMyExchanges),
        _boundedActions(_service.getGiftExchanges),
      ]);
      if (!mounted || request != _generation) return;
      final actions = <String, GiftExchange>{};
      for (final exchange in [...results[0], ...results[1]]) {
        if (exchange.giftId == widget.giftId &&
            (exchange.status == ExchangeStatus.pending ||
                (exchange.status == ExchangeStatus.confirmed &&
                    exchange.userId == ref.read(userProvider)?.id))) {
          actions[exchange.id] = exchange;
        }
      }
      setState(() {
        _exchangeActions = actions.values.toList();
        _exchangeError = null;
      });
    } catch (_) {
      if (mounted && request == _generation) {
        setState(() => _exchangeError = '待处理兑换暂时无法加载');
      }
    }
  }

  Future<List<GiftExchange>> _boundedActions(
    Future<PageResult<GiftExchange>> Function({int? page, int? pageSize}) fetch,
  ) async {
    final first = await fetch(page: 1, pageSize: 50);
    final pages = (first.total / first.pageSize).ceil();
    final all = <GiftExchange>[...first.list];
    for (var start = 2; start <= pages; start += 4) {
      final end = (start + 3).clamp(start, pages);
      final batch = await Future.wait([
        for (var page = start; page <= end; page++)
          fetch(page: page, pageSize: first.pageSize),
      ]);
      for (final result in batch) {
        all.addAll(result.list);
      }
    }
    final byId = <String, GiftExchange>{};
    for (final exchange in all) {
      if (exchange.giftId == widget.giftId &&
          (exchange.status == ExchangeStatus.pending ||
              (exchange.status == ExchangeStatus.confirmed &&
                  exchange.userId == ref.read(userProvider)?.id))) {
        byId[exchange.id] = exchange;
      }
    }
    return byId.values.toList();
  }

  Future<void> _loadBalance({int? generation, bool force = false}) {
    if (!mounted) return Future.value();
    if (!force && _balanceInFlight != null) return _balanceInFlight!;
    final future = _performBalanceLoad(
      generation: generation,
      balanceGeneration: ++_balanceGeneration,
    );
    _balanceInFlight = future;
    future.whenComplete(() {
      if (identical(_balanceInFlight, future)) {
        _balanceInFlight = null;
        if (mounted) setState(() => _balanceLoading = false);
      }
    });
    return future;
  }

  Future<void> _performBalanceLoad({
    int? generation,
    required int balanceGeneration,
  }) async {
    final request = generation ?? _generation;
    if (!mounted) return;
    setState(() {
      _balanceLoading = true;
      _balanceError = null;
    });
    try {
      final balance = await ref.read(pointsProvider.notifier).fetchBalance();
      if (!mounted ||
          request != _generation ||
          balanceGeneration != _balanceGeneration) {
        return;
      }
      setState(() {
        _balance = balance.balance;
        _balanceKnown = true;
      });
    } catch (_) {
      if (mounted &&
          request == _generation &&
          balanceGeneration == _balanceGeneration) {
        setState(() => _balanceError = '积分余额暂时无法加载');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final userId = ref.watch(userProvider)?.id;
    if (userId != null && userId != _lastUserId) {
      Future.microtask(_loadExchangeActions);
    }
    _lastUserId = userId;
    if (_loading && _gift == null) {
      return AppPage(
        appBar: AppBar(title: const Text('礼物详情')),
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        appBarBodyOffset: 12,
        contentAlignment: Alignment.topCenter,
        child: ContentState.loading(message: '正在加载礼物详情'),
      );
    }
    if (_gift == null) {
      return AppPage(
        appBar: AppBar(title: const Text('礼物详情')),
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        appBarBodyOffset: 12,
        contentAlignment: Alignment.topCenter,
        child: ContentState.error(
          message: _error ?? '礼物详情暂时无法加载',
          onRetry: _refresh,
        ),
      );
    }
    final gift = _gift!;
    return AppPage(
      appBar: AppBar(title: const Text('礼物详情')),
      onRefresh: _refresh,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      appBarBodyOffset: 12,
      contentAlignment: Alignment.topCenter,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Hero(gift: gift),
          const SizedBox(height: 14),
          RomanticCard(
            margin: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _DetailMetric(
                        label: '兑换价格',
                        value: gift.pointsCost == 0
                            ? '等待定价'
                            : '${gift.pointsCost} 积分',
                        icon: Icons.stars_rounded,
                        color: AppColors.honeyDeep,
                        background: AppColors.honeySoft,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _DetailMetric(
                        label: '库存',
                        value: '剩余 ${gift.remainingQuantity} 件',
                        icon: Icons.inventory_2_rounded,
                        color: AppColors.skyDeep,
                        background: AppColors.skySoft,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  _balanceLoading
                      ? '积分余额加载中'
                      : _balanceKnown
                      ? '你当前有 $_balance 积分'
                      : '积分余额未知',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          if (_exchangeActions.isNotEmpty) ...[
            Text('待确认兑换', style: theme.textTheme.headlineMedium),
            const SizedBox(height: 10),
            ..._exchangeActions.map(_exchangeCard),
          ],
          if (_exchangeError != null) ...[
            const SizedBox(height: 12),
            _errorCard(_exchangeError!, _loadExchangeActions),
          ],
          if (_balanceError != null) ...[
            const SizedBox(height: 12),
            _errorCard(_balanceError!, _balanceLoading ? null : _loadBalance),
          ],
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: AppColors.dangerDeep)),
          ],
          const SizedBox(height: 20),
          _primaryAction(gift),
        ],
      ),
    );
  }

  Widget _errorCard(String message, VoidCallback? retry) {
    return RomanticCard(
      margin: const EdgeInsets.only(bottom: 12),
      elevated: false,
      child: Row(
        children: [
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: AppColors.dangerDeep),
            ),
          ),
          TextButton(onPressed: retry, child: const Text('重试')),
        ],
      ),
    );
  }

  Widget _exchangeCard(GiftExchange exchange) {
    final identityKnown = _userId != null;
    final mine = exchange.userId == _userId;
    final canReceive = mine && exchange.status == ExchangeStatus.confirmed;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: RomanticCard(
        margin: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppColors.honeySoft,
                    borderRadius: BorderRadius.circular(17),
                    border: Border.all(
                      color: AppColors.honeyDeep.withValues(alpha: 0.12),
                    ),
                  ),
                  child: const Icon(
                    Icons.schedule_rounded,
                    color: AppColors.honeyDeep,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    canReceive
                        ? 'TA 已确认，收到后请完成兑换'
                        : mine
                        ? '你提交了 ${exchange.quantity} 个兑换请求'
                        : 'TA 提交了 ${exchange.quantity} 个兑换请求',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              ],
            ),
            if (identityKnown && canReceive) ...[
              const SizedBox(height: 12),
              RomanticButton.primary(
                label: '确认收到',
                loading: _locks.contains(exchange.id),
                onPressed: _locks.contains(exchange.id)
                    ? null
                    : () => _receive(exchange),
              ),
            ] else if (identityKnown && !mine) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: RomanticButton.primary(
                      label: '拒绝',
                      loading: _locks.contains(exchange.id),
                      onPressed: _locks.contains(exchange.id)
                          ? null
                          : () => _reject(exchange),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: RomanticButton.primary(
                      label: '确认',
                      loading: _locks.contains(exchange.id),
                      onPressed: _locks.contains(exchange.id)
                          ? null
                          : () => _confirm(exchange),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _primaryAction(Gift gift) {
    if (_userId == null) return const SizedBox.shrink();
    if (!_isCreator && gift.pointsCost == 0) {
      return RomanticButton.primary(
        label: '为这个礼物定价',
        icon: Icons.edit_rounded,
        loading: _locks.contains(gift.id),
        onPressed: _locks.contains(gift.id) ? null : () => _price(gift),
      );
    }
    if (_isCreator &&
        gift.pointsCost > 0 &&
        gift.remainingQuantity > 0 &&
        _exchangeActions.isEmpty &&
        _balanceAvailable) {
      return RomanticButton.primary(
        label: '立即兑换',
        icon: Icons.card_giftcard_rounded,
        loading: _locks.contains(gift.id),
        onPressed: _locks.contains(gift.id) ? null : () => _exchange(gift),
      );
    }
    return const SizedBox.shrink();
  }

  Future<void> _price(Gift gift) async {
    var price = 50.0;
    final selected = await showModalBottomSheet<int>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('设定积分价格'),
                Text('${price.toInt()} 积分'),
                Slider(
                  value: price,
                  min: 10,
                  max: 1000,
                  divisions: 99,
                  onChanged: (value) => setModalState(() => price = value),
                ),
                RomanticButton.primary(
                  label: '确认定价',
                  onPressed: () => Navigator.pop(context, price.toInt()),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (selected != null) {
      await _run(
        gift.id,
        () => _service.setGiftPrice(gift.id, selected),
        '定价成功',
      );
    }
  }

  Future<void> _exchange(Gift gift) async {
    if (!_balanceAvailable) {
      _message('积分余额尚未加载，请重试');
      return;
    }
    if (_balance < gift.pointsCost) {
      _message('积分不足');
      return;
    }
    final confirmed = await _confirmDialog(
      '确认兑换',
      '确定花费 ${gift.pointsCost} 积分兑换「${gift.name}」吗？',
    );
    if (!confirmed) return;
    await _run(gift.id, () => _service.exchangeGift(gift.id), '兑换成功，等待对方确认');
  }

  Future<void> _confirm(GiftExchange exchange) async {
    final confirmed = await _confirmDialog(
      '确认兑换',
      '确认「${exchange.giftName}」的兑换请求吗？',
    );
    if (confirmed) {
      await _run(
        exchange.id,
        () => _service.confirmExchange(exchange.id),
        '已确认兑换',
      );
    }
  }

  Future<void> _receive(GiftExchange exchange) async {
    final confirmed = await _confirmDialog(
      '确认收到',
      '确认已经收到「${exchange.giftName}」吗？',
    );
    if (confirmed) {
      await _run(
        exchange.id,
        () => _service.receiveExchange(exchange.id),
        '兑换已完成',
      );
    }
  }

  Future<void> _reject(GiftExchange exchange) async {
    var reasonInput = '';
    final reason = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('拒绝兑换'),
        content: TextField(
          onChanged: (value) => reasonInput = value,
          decoration: const InputDecoration(hintText: '请输入拒绝原因（必填）'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.dangerDeep,
            ),
            onPressed: () {
              final value = reasonInput.trim();
              if (value.isEmpty) {
                _message('请输入拒绝原因');
              } else {
                Navigator.pop(context, value);
              }
            },
            child: const Text('确认拒绝'),
          ),
        ],
      ),
    );
    if (reason != null) {
      await _run(
        exchange.id,
        () => _service.cancelExchange(exchange.id, reason: reason),
        '已拒绝兑换',
      );
    }
  }

  Future<void> _run(
    String id,
    Future<Object?> Function() action,
    String success,
  ) async {
    if (_locks.contains(id)) return;
    setState(() => _locks.add(id));
    try {
      await action();
      if (!mounted) return;
      _message(success);
      await _refresh();
    } catch (error) {
      if (mounted) _message('操作失败: $error');
    } finally {
      if (mounted) setState(() => _locks.remove(id));
    }
  }

  Future<bool> _confirmDialog(String title, String content) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(content),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('确认'),
            ),
          ],
        ),
      ) ??
      false;

  void _message(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

class _Hero extends StatelessWidget {
  final Gift gift;
  const _Hero({required this.gift});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final url = gift.image.isEmpty
        ? null
        : gift.image.startsWith('http')
        ? gift.image
        : '${AppConfig.apiBaseUrl}${gift.image.startsWith('/') ? '' : '/'}${gift.image}';
    return RomanticCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: SizedBox(
              height: 190,
              width: double.infinity,
              child: url == null
                  ? Container(
                      color: AppColors.peachSoft,
                      child: const Icon(
                        Icons.card_giftcard_rounded,
                        size: 60,
                        color: AppColors.strawberryDeep,
                      ),
                    )
                  : Image.network(
                      key: const ValueKey('gift-detail-image'),
                      url,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        color: AppColors.peachSoft,
                        child: const Icon(
                          Icons.card_giftcard_rounded,
                          size: 60,
                          color: AppColors.strawberryDeep,
                        ),
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            gift.name,
            style: theme.textTheme.headlineLarge?.copyWith(fontSize: 26),
          ),
          if (gift.description?.isNotEmpty == true) ...[
            const SizedBox(height: 6),
            Text(gift.description!, style: theme.textTheme.bodyLarge),
          ],
        ],
      ),
    );
  }
}

class _DetailMetric extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final Color background;

  const _DetailMetric({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.background,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.14)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 10),
          Text(label, style: theme.textTheme.bodySmall),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
