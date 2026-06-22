import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/app_config.dart';
import '../../models/gift.dart';
import '../../models/page_result.dart';
import '../../providers/couple_provider.dart';
import '../../providers/points_provider.dart';
import '../../providers/user_provider.dart';
import '../../services/gift_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/app_page.dart';
import '../../widgets/content_state.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/gradient_fab.dart';
import '../../widgets/icon_well.dart';
import '../../widgets/page_header.dart';
import '../../widgets/romantic_button.dart';
import '../../widgets/romantic_card.dart';

class GiftScreen extends ConsumerStatefulWidget {
  const GiftScreen({super.key});

  @override
  ConsumerState<GiftScreen> createState() => _GiftScreenState();
}

class _GiftScreenState extends ConsumerState<GiftScreen> {
  static const _pageSize = 20;
  final _service = GiftService();
  final _actionLocks = <String>{};
  List<Gift> _gifts = [];
  List<GiftExchange> _exchangeActions = [];
  bool _loading = false;
  bool _loadingMore = false;
  String? _error;
  String? _exchangeError;
  String? _loadMoreError;
  bool _balanceLoading = false;
  bool _balanceKnown = false;
  String? _balanceError;
  int _balance = 0;
  int _page = 1;
  int _total = 0;
  int _requestGeneration = 0;
  int _balanceGeneration = 0;
  Future<void>? _balanceInFlight;
  bool _wasBound = false;
  String? _lastUserId;

  @override
  void initState() {
    super.initState();
    _wasBound = ref.read(coupleProvider) != null;
    _lastUserId = ref.read(userProvider)?.id;
    Future.microtask(_refresh);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final couple = ref.watch(coupleProvider);
    final userId = ref.watch(userProvider)?.id;
    final bound = couple != null;
    if (bound && !_wasBound) Future.microtask(_refresh);
    if (bound && userId != null && userId != _lastUserId) {
      Future.microtask(_loadExchangeActions);
    }
    _wasBound = bound;
    _lastUserId = userId;
    if (!bound) {
      return AppPage(
        shellBottomPadding: 110,
        child: EmptyState(
          icon: Icons.favorite_rounded,
          title: '还没有绑定另一半',
          subtitle: '绑定后可一起完成任务赚积分',
          action: RomanticButton.primary(
            label: '去绑定',
            expanded: false,
            onPressed: () => context.push('/couple/bind'),
          ),
        ),
      );
    }

    return AppPage.scrollableBody(
      onRefresh: _refresh,
      shellBottomPadding: 120,
      floatingActionButton: GradientFab(
        key: const ValueKey('gift-create-fab'),
        semanticLabel: '添加礼物',
        onPressed: () => context.push('/gift/create').then((_) => _refresh()),
      ),
      bodyBuilder: (context, padding) => ListView(
        key: const ValueKey('gift-list-scroll'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: padding,
        children: [
          PageHeader(
            eyebrow: '愿望要被看见，也要知道还差多少',
            title: '礼物商城',
            titleStyle: theme.textTheme.headlineLarge?.copyWith(fontSize: 26),
          ),
          const SizedBox(height: 18),
          _BalanceCard(
            balance: _balance,
            loading: _balanceLoading,
            known: _balanceKnown,
            exchangeableCount: _exchangeable.length,
          ),
          const SizedBox(height: 18),
          if (_loading && _gifts.isEmpty)
            ContentState.loading(message: '正在加载礼物')
          else if (_error != null && _gifts.isEmpty)
            ContentState.error(message: _error!, onRetry: _refresh)
          else ...[
            if (_error != null) _inlineError(_error!, _refresh),
            if (_balanceError != null)
              _inlineError(
                _balanceError!,
                _balanceLoading ? null : _loadBalance,
              ),
            if (_exchangeError != null)
              _inlineError(_exchangeError!, _loadExchangeActions),
            if (_exchangeActions.isNotEmpty) ...[
              _sectionTitle('待确认'),
              ..._exchangeActions.map(_exchangeActionCard),
              const SizedBox(height: 16),
            ],
            if (_pendingPrice.isNotEmpty) ...[
              _sectionTitle('待定价'),
              ..._pendingPrice.map(_giftCard),
              const SizedBox(height: 16),
            ],
            if (_exchangeable.isNotEmpty) ...[
              _sectionTitle('可兑换'),
              _availableGrid(),
              const SizedBox(height: 16),
            ],
            if (_waitingPrice.isNotEmpty) ...[
              _sectionTitle('等待 TA 定价'),
              ..._waitingPrice.map(_giftCard),
              const SizedBox(height: 16),
            ],
            if (_gifts.isEmpty && _exchangeActions.isEmpty)
              EmptyState(
                icon: Icons.card_giftcard_rounded,
                title: '礼物空空如也',
                subtitle: '把第一个小愿望放进礼物柜',
              ),
            _loadMore(),
          ],
        ],
      ),
    );
  }

  List<Gift> get _pendingPrice => _gifts
      .where(
        (gift) =>
            _userId != null &&
            gift.creatorId != _userId &&
            gift.pointsCost == 0,
      )
      .toList();
  List<Gift> get _waitingPrice => _gifts
      .where(
        (gift) =>
            _userId != null &&
            gift.creatorId == _userId &&
            gift.pointsCost == 0,
      )
      .toList();
  List<Gift> get _exchangeable => _gifts
      .where(
        (gift) =>
            _userId != null &&
            gift.creatorId == _userId &&
            gift.pointsCost > 0 &&
            gift.remainingQuantity > 0,
      )
      .toList();
  String? get _userId => ref.read(userProvider)?.id;
  bool get _balanceAvailable => _balanceKnown && _balanceError == null;

  Future<void> _refresh() async {
    if (!mounted) return;
    if (ref.read(coupleProvider) == null) return;
    final generation = ++_requestGeneration;
    if (mounted) {
      setState(() {
        _loading = true;
        _loadingMore = false;
        _error = null;
        _exchangeError = null;
        _loadMoreError = null;
      });
    }
    try {
      final gifts = await _service.getGiftList(page: 1, pageSize: _pageSize);
      await _loadBalance(generation: generation, force: true);
      if (!mounted || generation != _requestGeneration) return;
      setState(() {
        _gifts = gifts.list;
        _page = gifts.page;
        _total = gifts.total;
      });
      await _loadExchangeActions(generation: generation);
    } catch (error) {
      if (mounted && generation == _requestGeneration) {
        setState(() => _error = '礼物列表暂时无法加载');
      }
    } finally {
      if (mounted && generation == _requestGeneration) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _loadExchangeActions({int? generation}) async {
    final request = generation ?? _requestGeneration;
    try {
      final results = await Future.wait([
        _boundedActions(_service.getMyExchanges),
        _boundedActions(_service.getGiftExchanges),
      ]);
      if (!mounted || request != _requestGeneration) return;
      final actions = <String, GiftExchange>{};
      for (final exchange in [...results[0], ...results[1]]) {
        if (exchange.status == ExchangeStatus.pending ||
            (exchange.status == ExchangeStatus.confirmed &&
                exchange.userId == _userId)) {
          actions[exchange.id] = exchange;
        }
      }
      setState(() {
        _exchangeActions = actions.values.toList();
        _exchangeError = null;
      });
    } catch (_) {
      if (mounted && request == _requestGeneration) {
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
      if (exchange.status == ExchangeStatus.pending ||
          (exchange.status == ExchangeStatus.confirmed &&
              exchange.userId == _userId)) {
        byId[exchange.id] = exchange;
      }
    }
    return byId.values.toList();
  }

  // Balance loading methods unchanged (same logic)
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
    final request = generation ?? _requestGeneration;
    if (!mounted) return;
    setState(() {
      _balanceLoading = true;
      _balanceError = null;
    });
    try {
      final balance = await ref.read(pointsProvider.notifier).fetchBalance();
      if (!mounted ||
          request != _requestGeneration ||
          balanceGeneration != _balanceGeneration) {
        return;
      }
      setState(() {
        _balance = balance.balance;
        _balanceKnown = true;
      });
    } catch (_) {
      if (mounted &&
          request == _requestGeneration &&
          balanceGeneration == _balanceGeneration) {
        setState(() => _balanceError = '积分余额暂时无法加载');
      }
    }
  }

  Future<void> _loadNext() async {
    if (_loadingMore || _gifts.length >= _total) return;
    final generation = _requestGeneration;
    setState(() {
      _loadingMore = true;
      _loadMoreError = null;
    });
    try {
      final result = await _service.getGiftList(
        page: _page + 1,
        pageSize: _pageSize,
      );
      if (!mounted || generation != _requestGeneration) return;
      setState(() {
        final byId = {for (final gift in _gifts) gift.id: gift};
        for (final gift in result.list) {
          byId[gift.id] = gift;
        }
        _gifts = byId.values.toList();
        _page = result.page;
        _total = result.total;
      });
    } catch (_) {
      if (mounted && generation == _requestGeneration) {
        setState(() => _loadMoreError = '加载更多失败');
      }
    } finally {
      if (mounted && generation == _requestGeneration) {
        setState(() => _loadingMore = false);
      }
    }
  }

  Widget _inlineError(String message, Future<void> Function()? retry) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: RomanticCard(
        margin: EdgeInsets.zero,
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
      ),
    );
  }

  Widget _loadMore() {
    if (_loadMoreError != null) {
      return _inlineError(_loadMoreError!, _loadNext);
    }
    if (_gifts.length >= _total) return const SizedBox.shrink();
    return RomanticButton.secondary(
      label: '加载更多',
      loading: _loadingMore,
      onPressed: _loadingMore ? null : _loadNext,
    );
  }

  Widget _sectionTitle(String title) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(title, style: Theme.of(context).textTheme.headlineMedium),
  );

  Widget _giftCard(Gift gift) {
    final theme = Theme.of(context);
    final canPrice =
        _userId != null && gift.pointsCost == 0 && gift.creatorId != _userId;
    final canExchange =
        _userId != null &&
        gift.creatorId == _userId &&
        gift.pointsCost > 0 &&
        gift.remainingQuantity > 0;
    final shortfall = _balanceAvailable
        ? (gift.pointsCost - _balance).clamp(0, 1 << 31)
        : 0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: RomanticCard(
        margin: EdgeInsets.zero,
        onTap: () => context.push('/gift/${gift.id}').then((_) => _refresh()),
        child: Row(
          children: [
            _GiftImage(image: gift.image, size: 64),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(gift.name, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    gift.pointsCost == 0
                        ? '等待定价 · 库存 ${gift.remainingQuantity}'
                        : shortfall > 0
                        ? '差 $shortfall 积分'
                        : '${gift.pointsCost} 积分 · 剩 ${gift.remainingQuantity}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            if (canPrice)
              RomanticButton.primary(
                label: '定价',
                expanded: false,
                compact: true,
                onPressed: () => _showPrice(gift),
              )
            else if (canExchange)
              RomanticButton.primary(
                label: '兑换',
                expanded: false,
                compact: true,
                onPressed: !_balanceAvailable || shortfall > 0
                    ? null
                    : () => _exchange(gift),
              ),
          ],
        ),
      ),
    );
  }

  Widget _availableGrid() {
    final textScale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);
    return GridView.builder(
      key: const ValueKey('gift-available-grid'),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        mainAxisExtent: 240 + ((textScale - 1) * 60),
      ),
      itemCount: _exchangeable.length,
      itemBuilder: (context, index) {
        final gift = _exchangeable[index];
        final shortfall = _balanceAvailable
            ? (gift.pointsCost - _balance).clamp(0, 1 << 31)
            : 0;
        return RomanticCard(
          margin: EdgeInsets.zero,
          padding: const EdgeInsets.all(12),
          onTap: () => context.push('/gift/${gift.id}').then((_) => _refresh()),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _GiftImage(image: gift.image, size: 180)),
              const SizedBox(height: 8),
              Text(
                gift.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                shortfall > 0
                    ? '差 $shortfall 积分'
                    : '${gift.pointsCost} 积分 · 剩 ${gift.remainingQuantity}',
                maxLines: 2,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              RomanticButton.primary(
                label: '兑换',
                expanded: true,
                compact: true,
                onPressed: !_balanceAvailable || shortfall > 0
                    ? null
                    : () => _exchange(gift),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _exchangeActionCard(GiftExchange exchange) {
    final identityKnown = _userId != null;
    final mine = exchange.userId == _userId;
    final canReceive = mine && exchange.status == ExchangeStatus.confirmed;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: RomanticCard(
        margin: EdgeInsets.zero,
        onTap: () => context.push('/gift/${exchange.giftId}'),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: AppColors.strawberrySoft,
                borderRadius: BorderRadius.circular(17),
                border: Border.all(
                  color: AppColors.strawberry.withValues(alpha: 0.12),
                ),
              ),
              child: const Icon(
                Icons.card_giftcard_rounded,
                color: AppColors.strawberry,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(exchange.giftName, style: theme.textTheme.titleMedium),
                  Text(
                    canReceive
                        ? 'TA 已确认，收到后请完成兑换'
                        : mine
                        ? '正在等待 TA 确认'
                        : 'TA 正在等待你确认',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            if (identityKnown && canReceive)
              RomanticButton.primary(
                label: '确认收到',
                expanded: false,
                compact: true,
                loading: _actionLocks.contains(exchange.id),
                onPressed: _actionLocks.contains(exchange.id)
                    ? null
                    : () => _receive(exchange),
              )
            else if (identityKnown && !mine)
              RomanticButton.primary(
                label: '处理',
                expanded: false,
                compact: true,
                loading: _actionLocks.contains(exchange.id),
                onPressed: _actionLocks.contains(exchange.id)
                    ? null
                    : () => _showProcess(exchange),
              ),
          ],
        ),
      ),
    );
  }

  // Action methods unchanged
  Future<void> _confirm(GiftExchange exchange) async {
    final ok = await _confirmDialog('确认兑换', '确认「${exchange.giftName}」的兑换请求吗？');
    if (!ok) return;
    await _runAction(
      exchange.id,
      () => _service.confirmExchange(exchange.id),
      '已确认兑换',
    );
  }

  Future<void> _showProcess(GiftExchange exchange) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('处理兑换请求', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              RomanticButton.primary(
                label: '确认兑换',
                compact: true,
                onPressed: () => Navigator.pop(context, 'confirm'),
              ),
              const SizedBox(height: 10),
              RomanticButton.primary(
                label: '拒绝兑换',
                compact: true,
                onPressed: () => Navigator.pop(context, 'reject'),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted || action == null) return;
    if (action == 'confirm') {
      await _confirm(exchange);
    } else {
      await _reject(exchange);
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
    if (reason == null) return;
    await _runAction(
      exchange.id,
      () => _service.cancelExchange(exchange.id, reason: reason),
      '已拒绝兑换',
    );
  }

  Future<void> _receive(GiftExchange exchange) async {
    final confirmed = await _confirmDialog(
      '确认收到',
      '确认已经收到「${exchange.giftName}」吗？',
    );
    if (!confirmed) return;
    await _runAction(
      exchange.id,
      () => _service.receiveExchange(exchange.id),
      '兑换已完成',
    );
  }

  Future<void> _showPrice(Gift gift) async {
    var price = 50.0;
    final value = await showModalBottomSheet<int>(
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
                Text('设定积分价格', style: Theme.of(context).textTheme.titleLarge),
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
                  compact: true,
                  onPressed: () => Navigator.pop(context, price.toInt()),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (value == null) return;
    await _runAction(
      gift.id,
      () => _service.setGiftPrice(gift.id, value),
      '定价成功',
    );
  }

  Future<void> _exchange(Gift gift) async {
    if (!_balanceAvailable) {
      _message('积分余额尚未加载，请重试');
      return;
    }
    final max = (_balance ~/ gift.pointsCost).clamp(0, gift.remainingQuantity);
    if (max <= 0) {
      _message('积分不足');
      return;
    }
    var quantity = 1;
    if (gift.remainingQuantity > 1) {
      final result = await showDialog<int>(
        context: context,
        builder: (context) => StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: const Text('确认兑换'),
            content: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  tooltip: '减少兑换数量',
                  onPressed: quantity > 1
                      ? () => setDialogState(() => quantity--)
                      : null,
                  icon: const Icon(Icons.remove_rounded),
                ),
                Text('$quantity'),
                IconButton(
                  tooltip: '增加兑换数量',
                  onPressed: quantity < max
                      ? () => setDialogState(() => quantity++)
                      : null,
                  icon: const Icon(Icons.add_rounded),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('取消'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, quantity),
                child: const Text('确认兑换'),
              ),
            ],
          ),
        ),
      );
      if (result == null) return;
      quantity = result;
    } else if (!await _confirmDialog(
      '确认兑换',
      '确定花费 ${gift.pointsCost} 积分兑换「${gift.name}」吗？',
    )) {
      return;
    }
    await _runAction(
      gift.id,
      () => _service.exchangeGift(gift.id, quantity: quantity),
      '兑换成功，等待对方确认',
    );
  }

  Future<void> _runAction(
    String id,
    Future<Object?> Function() action,
    String success,
  ) async {
    if (_actionLocks.contains(id)) return;
    setState(() => _actionLocks.add(id));
    try {
      await action();
      if (!mounted) return;
      _message(success);
      await _refresh();
    } catch (error) {
      if (mounted) _message('操作失败: $error');
    } finally {
      if (mounted) setState(() => _actionLocks.remove(id));
    }
  }

  Future<bool> _confirmDialog(String title, String content) async {
    return await showDialog<bool>(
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
  }

  void _message(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

class _BalanceCard extends StatelessWidget {
  final int balance;
  final bool loading;
  final bool known;
  final int exchangeableCount;
  const _BalanceCard({
    required this.balance,
    required this.loading,
    required this.known,
    required this.exchangeableCount,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return RomanticCard(
      key: const ValueKey('gift-balance-card'),
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: Row(
        children: [
          const IconWell(
            icon: Icons.star_rounded,
            semanticLabel: '积分',
            size: 46,
            iconSize: 23,
            backgroundColor: AppColors.honeySoft,
            foregroundColor: AppColors.honeyDeep,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('我的积分', style: theme.textTheme.titleMedium),
                Text(
                  '可兑换 $exchangeableCount 个愿望',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            loading
                ? '加载中'
                : known
                ? '$balance'
                : '--',
            style: theme.textTheme.displayLarge?.copyWith(
              color: AppColors.strawberryDeep,
            ),
          ),
        ],
      ),
    );
  }
}

class _GiftImage extends StatelessWidget {
  final String image;
  final double size;
  const _GiftImage({required this.image, required this.size});

  @override
  Widget build(BuildContext context) {
    final resolved = image.isEmpty
        ? null
        : image.startsWith('http')
        ? image
        : '${AppConfig.apiBaseUrl}${image.startsWith('/') ? '' : '/'}$image';
    return ClipRRect(
      borderRadius: BorderRadius.circular(17),
      child: SizedBox(
        width: size,
        height: size,
        child: resolved == null
            ? Container(
                color: AppColors.peachSoft,
                child: const Icon(
                  Icons.card_giftcard_rounded,
                  color: AppColors.strawberryDeep,
                ),
              )
            : Image.network(
                resolved,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  color: AppColors.peachSoft,
                  child: const Icon(
                    Icons.card_giftcard_rounded,
                    color: AppColors.strawberryDeep,
                  ),
                ),
              ),
      ),
    );
  }
}
