import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/gift.dart';
import '../../services/gift_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/app_page.dart';
import '../../widgets/content_state.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/page_header.dart';
import '../../widgets/romantic_button.dart';
import '../../widgets/romantic_card.dart';
import '../../widgets/status_badge.dart';

class ExchangesScreen extends ConsumerStatefulWidget {
  const ExchangesScreen({super.key});

  @override
  ConsumerState<ExchangesScreen> createState() => _ExchangesScreenState();
}

enum _ExchangeFilter { all, pending, completed }

class _ExchangesScreenState extends ConsumerState<ExchangesScreen> {
  static const _pageSize = 20;
  final _service = GiftService();
  final _actionLocks = <String>{};
  List<GiftExchange> _records = [];
  _ExchangeFilter _filter = _ExchangeFilter.all;
  bool _loading = false;
  bool _loadingMore = false;
  String? _error;
  String? _loadMoreError;
  int _page = 1;
  int _total = 0;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    Future.microtask(_refresh);
  }

  List<GiftExchange> get _visible => switch (_filter) {
    _ExchangeFilter.all => _records,
    _ExchangeFilter.pending =>
      _records
          .where((record) => record.status == ExchangeStatus.pending)
          .toList(),
    _ExchangeFilter.completed =>
      _records
          .where((record) => record.status == ExchangeStatus.completed)
          .toList(),
  };
  bool get _hasMore => _records.length < _total;

  Future<void> _refresh() async {
    if (!mounted) return;
    final generation = ++_generation;
    setState(() {
      _loading = true;
      _loadingMore = false;
      _error = null;
      _loadMoreError = null;
    });
    try {
      final result = await _service.getMyExchanges(
        page: 1,
        pageSize: _pageSize,
      );
      if (!mounted || generation != _generation) return;
      setState(() {
        _records = result.list;
        _page = result.page;
        _total = result.total;
      });
    } catch (_) {
      if (mounted && generation == _generation) {
        setState(() => _error = '兑换记录暂时无法加载');
      }
    } finally {
      if (mounted && generation == _generation) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _loadNext() async {
    if (_loadingMore || !_hasMore) return;
    final generation = _generation;
    setState(() {
      _loadingMore = true;
      _loadMoreError = null;
    });
    try {
      final result = await _service.getMyExchanges(
        page: _page + 1,
        pageSize: _pageSize,
      );
      if (!mounted || generation != _generation) return;
      setState(() {
        final byId = {for (final item in _records) item.id: item};
        for (final item in result.list) {
          byId[item.id] = item;
        }
        _records = byId.values.toList();
        _page = result.page;
        _total = result.total;
      });
    } catch (_) {
      if (mounted && generation == _generation) {
        setState(() => _loadMoreError = '加载更多失败');
      }
    } finally {
      if (mounted && generation == _generation) {
        setState(() => _loadingMore = false);
      }
    }
  }

  Future<void> _selectFilter(_ExchangeFilter filter) async {
    setState(() => _filter = filter);
    for (var attempt = 0; attempt < 5; attempt++) {
      if (_visible.isNotEmpty || !_hasMore || _loadMoreError != null) return;
      await _loadNext();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppPage.scrollableBody(
      appBar: AppBar(title: const Text('兑换记录')),
      onRefresh: _refresh,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      appBarBodyOffset: 12,
      contentAlignment: Alignment.topCenter,
      bodyBuilder: (context, padding) => ListView(
        key: const ValueKey('exchange-records-scroll'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: padding,
        children: [
          const PageHeader(eyebrow: '每一次兑换都保留一条小记录', title: '兑换记录'),
          const SizedBox(height: 18),
          RomanticCard(
            margin: EdgeInsets.zero,
            padding: const EdgeInsets.all(6),
            child: Row(
              children: [
                for (final item in _ExchangeFilter.values)
                  Expanded(
                    child: Semantics(
                      selected: _filter == item,
                      button: true,
                      child: InkWell(
                        onTap: () => _selectFilter(item),
                        borderRadius: BorderRadius.circular(21),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          constraints: const BoxConstraints(minHeight: 42),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            gradient: _filter == item
                                ? AppColors.primaryGradient
                                : null,
                            borderRadius: BorderRadius.circular(21),
                          ),
                          child: Text(
                            item.label,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              color: _filter == item
                                  ? AppColors.cream0
                                  : AppColors.muted,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          if (_loading && _records.isEmpty)
            ContentState.loading(message: '正在加载兑换记录')
          else if (_error != null && _records.isEmpty)
            ContentState.error(message: _error!, onRetry: _refresh)
          else if (_visible.isEmpty && !_hasMore)
            const EmptyState(icon: Icons.receipt_long_rounded, title: '暂无兑换记录')
          else ...[
            if (_error != null)
              _inlineError(_error!, _refresh)
            else if (_loadMoreError != null)
              _inlineError(_loadMoreError!, _loadNext),
            ..._visible.map(_card),
            if (_hasMore && _loadMoreError == null)
              RomanticButton.secondary(
                label: _visible.isEmpty ? '查找更多记录' : '加载更多',
                loading: _loadingMore,
                onPressed: _loadingMore ? null : _loadNext,
              ),
          ],
        ],
      ),
    );
  }

  Widget _inlineError(String message, Future<void> Function() retry) {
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

  Widget _card(GiftExchange exchange) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: RomanticCard(
        margin: EdgeInsets.zero,
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: _iconBg(exchange.status),
                    borderRadius: BorderRadius.circular(17),
                    border: Border.all(
                      color: _iconFg(exchange.status).withValues(alpha: 0.12),
                    ),
                  ),
                  child: Icon(
                    Icons.card_giftcard_rounded,
                    color: _iconFg(exchange.status),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        exchange.giftName,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_localTime(exchange.createdAt)} · ${_statusLabel(exchange.status)}',
                        style: theme.textTheme.bodySmall,
                      ),
                      if (exchange.cancelReason?.isNotEmpty == true)
                        Text(
                          exchange.cancelReason!,
                          style: const TextStyle(color: AppColors.dangerDeep),
                        ),
                    ],
                  ),
                ),
                StatusBadge.exchangeStatus(exchange.status.name),
              ],
            ),
            if (exchange.status == ExchangeStatus.confirmed) ...[
              const SizedBox(height: 12),
              RomanticButton.primary(
                label: '确认收到',
                loading: _actionLocks.contains(exchange.id),
                onPressed: _actionLocks.contains(exchange.id)
                    ? null
                    : () => _receive(exchange),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _iconBg(ExchangeStatus status) => switch (status) {
    ExchangeStatus.pending => AppColors.strawberrySoft,
    ExchangeStatus.confirmed => AppColors.mintSoft,
    ExchangeStatus.completed => AppColors.mintSoft,
    ExchangeStatus.cancelled => AppColors.dangerSoft,
  };
  Color _iconFg(ExchangeStatus status) => switch (status) {
    ExchangeStatus.pending => AppColors.strawberry,
    ExchangeStatus.confirmed => AppColors.mintDeep,
    ExchangeStatus.completed => AppColors.mintDeep,
    ExchangeStatus.cancelled => AppColors.dangerDeep,
  };

  Future<void> _receive(GiftExchange exchange) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认收到'),
        content: Text('确认已经收到「${exchange.giftName}」吗？'),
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
    );
    if (confirmed != true || _actionLocks.contains(exchange.id)) return;
    setState(() => _actionLocks.add(exchange.id));
    try {
      await _service.receiveExchange(exchange.id);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('兑换已完成')));
      await _refresh();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('操作失败: $error')));
      }
    } finally {
      if (mounted) setState(() => _actionLocks.remove(exchange.id));
    }
  }

  String _statusLabel(ExchangeStatus status) => switch (status) {
    ExchangeStatus.pending => '等待确认',
    ExchangeStatus.confirmed => '已确认',
    ExchangeStatus.completed => '已完成',
    ExchangeStatus.cancelled => '已取消',
  };

  String _localTime(String value) {
    final date = DateTime.tryParse(value)?.toLocal();
    if (date == null) return value;
    return '${date.month} 月 ${date.day} 日 ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}

extension on _ExchangeFilter {
  String get label => switch (this) {
    _ExchangeFilter.all => '全部',
    _ExchangeFilter.pending => '待确认',
    _ExchangeFilter.completed => '已完成',
  };
}
