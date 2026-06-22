import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/app_config.dart';
import '../../models/couple.dart';
import '../../models/gift.dart';
import '../../models/page_result.dart';
import '../../models/task.dart';
import '../../models/user.dart';
import '../../providers/auth_provider.dart';
import '../../providers/couple_provider.dart';
import '../../providers/points_provider.dart';
import '../../providers/user_provider.dart';
import '../../services/gift_service.dart';
import '../../services/task_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/app_page.dart';
import '../../widgets/content_state.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/icon_well.dart';
import '../../widgets/page_header.dart';
import '../../widgets/romantic_button.dart';
import '../../widgets/romantic_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final TaskService _taskService = TaskService();
  final GiftService _giftService = GiftService();

  bool _loading = false;
  String? _error;
  List<Task> _acceptedTasks = [];
  List<Task> _partnerTasks = [];
  List<Task> _pendingConfirmTasks = [];
  List<Gift> _pendingPriceGifts = [];
  int _partnerTasksTotal = 0;
  int _pendingConfirmTasksTotal = 0;
  int _pendingExchangesTotal = 0;
  int _pendingPriceGiftsTotal = 0;
  ProviderSubscription<User?>? _userSubscription;
  Completer<void>? _fetchCompleter;
  bool _fetchQueued = false;

  @override
  void initState() {
    super.initState();
    _userSubscription = ref.listenManual<User?>(userProvider, (previous, next) {
      if (previous == null && next != null) {
        _fetchData();
      }
    });
    _fetchData();
  }

  @override
  void dispose() {
    _userSubscription?.close();
    super.dispose();
  }

  Future<void> _fetchData() {
    final active = _fetchCompleter;
    if (active != null) {
      _fetchQueued = true;
      return active.future;
    }
    final completer = Completer<void>();
    _fetchCompleter = completer;
    unawaited(_drainFetches(completer));
    return completer.future;
  }

  Future<void> _drainFetches(Completer<void> completer) async {
    try {
      do {
        _fetchQueued = false;
        await _runFetchData();
      } while (_fetchQueued && mounted);
      completer.complete();
    } catch (error, stackTrace) {
      completer.completeError(error, stackTrace);
    } finally {
      _fetchCompleter = null;
    }
  }

  Future<void> _runFetchData() async {
    final authState = ref.read(authProvider);
    final coupleNotifier = ref.read(coupleProvider.notifier);
    final pointsNotifier = ref.read(pointsProvider.notifier);
    final userId = ref.read(userProvider)?.id;
    if (!authState.isLoggedIn) return;
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final couple = await coupleNotifier.fetchCoupleInfo();
      if (!mounted) return;
      if (couple == null) {
        setState(() {
          _acceptedTasks = const [];
          _partnerTasks = const [];
          _pendingConfirmTasks = const [];
          _pendingPriceGifts = const [];
          _partnerTasksTotal = 0;
          _pendingConfirmTasksTotal = 0;
          _pendingExchangesTotal = 0;
          _pendingPriceGiftsTotal = 0;
          _error = null;
          _loading = false;
        });
        return;
      }
      await pointsNotifier.fetchBalance();
      if (!mounted) return;
      final results = await Future.wait<Object>([
        _fetchTasks(userId),
        _fetchGiftData(userId),
      ]);
      if (!mounted || _fetchQueued) return;
      final tasks = results[0] as _HomeTaskData;
      final gifts = results[1] as _HomeGiftData;
      setState(() {
        _acceptedTasks = tasks.accepted;
        _partnerTasks = tasks.partner;
        _pendingConfirmTasks = tasks.pendingConfirm;
        _partnerTasksTotal = tasks.partnerTotal;
        _pendingConfirmTasksTotal = tasks.pendingConfirmTotal;
        _pendingPriceGifts = gifts.pendingPriceGifts;
        _pendingExchangesTotal = gifts.pendingExchangesTotal;
        _pendingPriceGiftsTotal = gifts.pendingPriceGiftsTotal;
        _loading = false;
      });
    } catch (_) {
      if (!mounted || _fetchQueued) return;
      setState(() {
        _error = '暂时无法加载首页内容，请稍后重试';
        _loading = false;
      });
    }
  }

  Future<_HomeTaskData> _fetchTasks(String? userId) async {
    final results = await Future.wait<List<Task>>([
      _fetchAllPages(
        (page, pageSize) => _taskService.getTaskList(
          query: QueryTaskParams(
            role: 'assignee',
            page: page,
            pageSize: pageSize,
          ),
        ),
      ),
      _fetchAllPages(
        (page, pageSize) => _taskService.getTaskList(
          query: QueryTaskParams(
            status: TaskStatus.pending,
            page: page,
            pageSize: pageSize,
          ),
        ),
      ),
      _fetchAllPages(
        (page, pageSize) => _taskService.getTaskList(
          query: QueryTaskParams(
            status: TaskStatus.completed,
            page: page,
            pageSize: pageSize,
          ),
        ),
      ),
    ]);
    final accepted = _uniqueTasks(
      results[0].where(
        (task) =>
            task.status == TaskStatus.accepted ||
            task.status == TaskStatus.inProgress,
      ),
    );
    final partner = _uniqueTasks(
      results[1].where(
        (task) => task.assigneeId == userId && task.creatorId != userId,
      ),
    );
    final pendingConfirm = _uniqueTasks(
      results[2].where((task) => task.creatorId == userId),
    );
    return _HomeTaskData(
      accepted: accepted.take(3).toList(),
      partner: partner.take(3).toList(),
      pendingConfirm: pendingConfirm.take(3).toList(),
      partnerTotal: partner.length,
      pendingConfirmTotal: pendingConfirm.length,
    );
  }

  Future<_HomeGiftData> _fetchGiftData(String? userId) async {
    final results = await Future.wait<List<Object>>([
      _fetchAllPages(
        (page, pageSize) =>
            _giftService.getGiftList(page: page, pageSize: pageSize),
      ),
      _fetchAllPages(
        (page, pageSize) =>
            _giftService.getMyExchanges(page: page, pageSize: pageSize),
      ),
      _fetchAllPages(
        (page, pageSize) =>
            _giftService.getGiftExchanges(page: page, pageSize: pageSize),
      ),
    ]);
    final gifts = results[0].cast<Gift>();
    final myExchanges = results[1].cast<GiftExchange>();
    final giftExchanges = results[2].cast<GiftExchange>();
    final pendingPriceGifts = gifts
        .where((gift) => gift.creatorId != userId && gift.pointsCost == 0)
        .toList();
    final pending = <String, GiftExchange>{};
    for (final exchange in [...myExchanges, ...giftExchanges]) {
      if (exchange.status == ExchangeStatus.pending) {
        pending[exchange.id] = exchange;
      }
    }
    return _HomeGiftData(
      pendingPriceGifts: pendingPriceGifts.take(3).toList(),
      pendingPriceGiftsTotal: pendingPriceGifts.length,
      pendingExchangesTotal: pending.length,
    );
  }

  Future<List<T>> _fetchAllPages<T>(
    Future<PageResult<T>> Function(int page, int pageSize) fetchPage,
  ) async {
    const requestedPageSize = 50;
    const maxConcurrentPages = 4;
    final first = await fetchPage(1, requestedPageSize);
    final pageSize = first.pageSize > 0 ? first.pageSize : requestedPageSize;
    final pageCount = (first.total / pageSize).ceil();
    if (pageCount <= 1) return first.list;
    final items = [...first.list];
    for (
      var batchStart = 2;
      batchStart <= pageCount;
      batchStart += maxConcurrentPages
    ) {
      final batchEnd = batchStart + maxConcurrentPages - 1 < pageCount
          ? batchStart + maxConcurrentPages - 1
          : pageCount;
      final batch = await Future.wait([
        for (var page = batchStart; page <= batchEnd; page++)
          fetchPage(page, pageSize),
      ]);
      for (final result in batch) {
        items.addAll(result.list);
      }
    }
    return items;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final couple = ref.watch(coupleProvider);
    if (couple == null) {
      return _UnboundHome(onBind: () => context.push('/couple/bind'));
    }

    final pendingCount =
        _pendingConfirmTasksTotal +
        _partnerTasksTotal +
        _pendingExchangesTotal +
        _pendingPriceGiftsTotal;
    final todayTasks = _uniqueTasks([
      ..._acceptedTasks,
      ..._partnerTasks,
      ..._pendingConfirmTasks,
    ]);

    return AppPage(
      onRefresh: _fetchData,
      shellBottomPadding: 104,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PageHeader(
            eyebrow: '今天也要把喜欢说出来',
            title: '情侣专属空间',
            titleStyle: theme.textTheme.headlineLarge?.copyWith(fontSize: 26),
          ),
          const SizedBox(height: 22),
          _CoupleSummary(couple: couple),
          const SizedBox(height: 16),
          _PendingActionsCard(
            count: pendingCount,
            onTap: () => context.go('/task'),
          ),
          if (_loading) ...[
            const SizedBox(height: 14),
            ContentState.loading(message: '正在更新甜蜜日常'),
          ],
          if (_error != null) ...[
            const SizedBox(height: 14),
            ContentState.error(message: _error!, onRetry: _fetchData),
          ],
          const SizedBox(height: 28),
          _SectionHeader(title: '今天的小任务', onTap: () => context.go('/task')),
          const SizedBox(height: 12),
          if (todayTasks.isEmpty)
            const EmptyState(
              icon: Icons.task_alt_rounded,
              title: '今天还没有小任务',
              subtitle: '去任务页为彼此安排一件暖心小事',
            )
          else
            ...todayTasks
                .take(3)
                .map(
                  (task) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _TaskCard(
                      task: task,
                      onTap: () => context.push('/task/${task.id}'),
                    ),
                  ),
                ),
          const SizedBox(height: 18),
          _SectionHeader(title: '愿望礼物', onTap: () => context.go('/gift')),
          const SizedBox(height: 12),
          if (_pendingPriceGifts.isEmpty)
            const EmptyState(
              icon: Icons.card_giftcard_rounded,
              title: '还没有待定价的愿望礼物',
              subtitle: '去礼物页看看彼此最近想要什么',
            )
          else
            ..._pendingPriceGifts.map(
              (gift) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _GiftCard(
                  gift: gift,
                  onTap: () => context.push('/gift/${gift.id}'),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CoupleSummary extends StatelessWidget {
  final CoupleInfo couple;

  const _CoupleSummary({required this.couple});

  @override
  Widget build(BuildContext context) {
    final days = _daysTogether(couple);
    final theme = Theme.of(context);
    return RomanticCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
      child: Column(
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 16,
            runSpacing: 12,
            children: [
              _PersonCircle(
                label: '我',
                avatar: couple.userAvatar,
                outerColor: AppColors.strawberrySoft,
                innerColor: AppColors.peach,
              ),
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.primaryGradient,
                  boxShadow: AppColors.primaryGlow(0.22),
                ),
                child: const Icon(
                  Icons.favorite_rounded,
                  color: AppColors.cream0,
                  size: 26,
                ),
              ),
              _PersonCircle(
                label: 'TA',
                avatar: couple.partnerAvatar,
                outerColor: AppColors.skySoft,
                innerColor: AppColors.sky,
              ),
            ],
          ),
          const SizedBox(height: 22),
          Text(
            '在一起 $days 天',
            key: const ValueKey('home-days-value'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: AppColors.strawberryDeep,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _PersonCircle extends StatelessWidget {
  final String label;
  final String avatar;
  final Color outerColor;
  final Color innerColor;

  const _PersonCircle({
    required this.label,
    required this.avatar,
    required this.outerColor,
    required this.innerColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 84,
      height: 84,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(shape: BoxShape.circle, color: outerColor),
      child: CircleAvatar(
        backgroundColor: innerColor,
        foregroundImage: avatar.isEmpty
            ? null
            : NetworkImage(_avatarUrl(avatar)),
        child: avatar.isEmpty
            ? Text(
                label,
                style: const TextStyle(
                  color: AppColors.cream0,
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                ),
              )
            : null,
      ),
    );
  }
}

class _PendingActionsCard extends StatelessWidget {
  final int count;
  final VoidCallback onTap;

  const _PendingActionsCard({required this.count, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return RomanticCard(
      margin: EdgeInsets.zero,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.mintSoft,
              borderRadius: BorderRadius.circular(17),
              border: Border.all(
                color: AppColors.mintDeep.withValues(alpha: 0.12),
              ),
            ),
            child: const Icon(
              Icons.checklist_rounded,
              color: AppColors.mintDeep,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$count 件待处理', style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Text('任务确认、礼物定价和兑换请求', style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback onTap;

  const _SectionHeader({required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: title,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              title,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ),
        ),
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback onTap;

  const _TaskCard({required this.task, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return RomanticCard(
      margin: EdgeInsets.zero,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: Row(
        children: [
          IconWell(
            key: ValueKey('home-task-icon-${task.id}'),
            icon: Icons.favorite_rounded,
            semanticLabel: '任务',
            size: 46,
            iconSize: 23,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium,
                ),
                if (task.points > 0) ...[
                  const SizedBox(height: 5),
                  Text(
                    '完成后 +${task.points} 蜂蜜积分',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (task.points > 0)
            Container(
              key: ValueKey('home-task-points-${task.id}'),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: AppColors.honeySoft,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: AppColors.honeyDeep.withValues(alpha: 0.18),
                ),
              ),
              child: Text(
                '+${task.points}',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: AppColors.honeyDeep,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _GiftCard extends StatelessWidget {
  final Gift gift;
  final VoidCallback onTap;

  const _GiftCard({required this.gift, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return RomanticCard(
      margin: EdgeInsets.zero,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: Row(
        children: [
          IconWell(
            key: ValueKey('home-gift-icon-${gift.id}'),
            icon: Icons.card_giftcard_rounded,
            semanticLabel: '礼物',
            backgroundColor: AppColors.skySoft,
            foregroundColor: AppColors.sky,
            size: 46,
            iconSize: 23,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  gift.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 5),
                Text(
                  gift.pointsCost == 0
                      ? '等待你来定价'
                      : '还差 ${gift.pointsCost} 积分可兑换',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
        ],
      ),
    );
  }
}

class _UnboundHome extends StatelessWidget {
  final VoidCallback onBind;

  const _UnboundHome({required this.onBind});

  @override
  Widget build(BuildContext context) {
    return AppPage(
      shellBottomPadding: 104,
      child: EmptyState(
        icon: Icons.favorite_rounded,
        title: '还没有绑定另一半',
        subtitle: '绑定后可一起完成任务赚积分',
        action: RomanticButton.primary(
          label: '去绑定',
          onPressed: onBind,
          expanded: false,
        ),
      ),
    );
  }
}

int _daysTogether(CoupleInfo couple) {
  final raw = couple.anniversary ?? couple.boundAt;
  return _parseDays(raw);
}

int _parseDays(String raw) {
  final start = DateTime.tryParse(raw);
  if (start == null) return 0;
  final now = DateTime.now();
  return DateTime(
        now.year,
        now.month,
        now.day,
      ).difference(DateTime(start.year, start.month, start.day)).inDays +
      1;
}

String _avatarUrl(String avatar) => avatar.startsWith('http')
    ? avatar
    : '${AppConfig.apiBaseUrl}${avatar.startsWith('/') ? '' : '/'}$avatar';

List<Task> _uniqueTasks(Iterable<Task> tasks) {
  final unique = <String, Task>{};
  for (final task in tasks) {
    unique.putIfAbsent(task.id, () => task);
  }
  return unique.values.toList();
}

class _HomeTaskData {
  final List<Task> accepted;
  final List<Task> partner;
  final List<Task> pendingConfirm;
  final int partnerTotal;
  final int pendingConfirmTotal;

  const _HomeTaskData({
    required this.accepted,
    required this.partner,
    required this.pendingConfirm,
    required this.partnerTotal,
    required this.pendingConfirmTotal,
  });
}

class _HomeGiftData {
  final List<Gift> pendingPriceGifts;
  final int pendingPriceGiftsTotal;
  final int pendingExchangesTotal;

  const _HomeGiftData({
    required this.pendingPriceGifts,
    required this.pendingPriceGiftsTotal,
    required this.pendingExchangesTotal,
  });
}
