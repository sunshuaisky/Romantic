import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../core/config/app_config.dart';
import '../../models/couple.dart';
import '../../models/user.dart';
import '../../providers/auth_provider.dart';
import '../../providers/couple_provider.dart';
import '../../providers/points_provider.dart';
import '../../providers/user_provider.dart';
import '../../services/user_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/app_page.dart';
import '../../widgets/content_state.dart';
import '../../widgets/romantic_button.dart';
import '../../widgets/romantic_card.dart';

class MeScreen extends ConsumerStatefulWidget {
  const MeScreen({super.key});

  @override
  ConsumerState<MeScreen> createState() => _MeScreenState();
}

class _MeScreenState extends ConsumerState<MeScreen> {
  bool _loading = true;
  bool _coupleResolved = false;
  String? _error;
  bool _operationRunning = false;
  bool _avatarRunning = false;
  bool _logoutRunning = false;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() {
    if (!_beginOperation()) return Future.value();
    final coupleNotifier = ref.read(coupleProvider.notifier);
    final userNotifier = ref.read(userProvider.notifier);
    final pointsNotifier = ref.read(pointsProvider.notifier);
    return () async {
      if (mounted) {
        setState(() {
          _loading = true;
          _error = null;
        });
      }
      try {
        final couple = await coupleNotifier.fetchCoupleInfo();
        if (mounted) setState(() => _coupleResolved = true);
        final futures = <Future<Object?>>[userNotifier.fetchUserInfo()];
        if (couple != null) {
          futures.add(pointsNotifier.fetchBalance());
        }
        await Future.wait(futures);
      } catch (error) {
        if (mounted) setState(() => _error = _message(error));
      } finally {
        if (mounted) setState(() => _loading = false);
        _endOperation();
      }
    }();
  }

  Future<void> _pickAndUploadAvatar() async {
    if (!_beginOperation()) return;
    if (mounted) setState(() => _avatarRunning = true);
    try {
      final image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 80,
      );
      if (image == null || !mounted) return;
      final avatar = await UserService().uploadAvatar(File(image.path));
      if (!mounted) return;
      await ref
          .read(userProvider.notifier)
          .updateProfile(UpdateUserParams(avatar: avatar));
      if (mounted) _showMessage('头像已更新');
    } catch (error) {
      if (mounted) _showMessage('上传失败：${_message(error)}');
    } finally {
      if (mounted) setState(() => _avatarRunning = false);
      _endOperation();
    }
  }

  Future<void> _editNickname() async {
    if (!_beginOperation()) return;
    try {
      final nickname = await showDialog<String>(
        context: context,
        builder: (context) => _NicknameDialog(
          initialValue: ref.read(userProvider)?.nickname ?? '',
        ),
      );
      if (nickname == null || !mounted) return;
      await ref
          .read(userProvider.notifier)
          .updateProfile(UpdateUserParams(nickname: nickname));
      if (mounted) _showMessage('昵称已更新');
    } catch (error) {
      if (mounted) _showMessage('更新失败：${_message(error)}');
    } finally {
      _endOperation();
    }
  }

  Future<void> _openAnniversarySettings() async {
    if (!_beginOperation()) return;
    try {
      final action = await showDialog<_CoupleAction>(
        context: context,
        builder: (context) => AlertDialog(
          titlePadding: const EdgeInsets.fromLTRB(22, 18, 14, 0),
          contentPadding: const EdgeInsets.fromLTRB(22, 14, 22, 22),
          title: Row(
            children: [
              const Expanded(child: Text('纪念日设置')),
              IconButton(
                tooltip: '关闭',
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.strawberrySoft,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.strawberry.withValues(alpha: 0.12),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: const BoxDecoration(
                        color: AppColors.cream0,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.favorite_rounded,
                        color: AppColors.strawberry,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '修改相恋纪念日，或解除当前情侣关系。',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () =>
                          Navigator.pop(context, _CoupleAction.unbind),
                      child: const Text('解除绑定'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: RomanticButton.primary(
                      label: '修改纪念日',
                      compact: true,
                      onPressed: () =>
                          Navigator.pop(context, _CoupleAction.anniversary),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
      if (!mounted) return;
      if (action == _CoupleAction.anniversary) {
        await _updateAnniversary();
      } else if (action == _CoupleAction.unbind) {
        await _confirmUnbind();
      }
    } finally {
      _endOperation();
    }
  }

  Future<void> _updateAnniversary() async {
    final couple = ref.read(coupleProvider);
    if (couple == null) return;
    final initial = _date(couple.anniversary ?? couple.boundAt);
    final selected = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      helpText: '选择纪念日',
    );
    if (selected == null || !mounted) return;
    try {
      await ref
          .read(coupleProvider.notifier)
          .updateAnniversary(DateFormat('yyyy-MM-dd').format(selected));
      if (mounted) _showMessage('纪念日已更新');
    } catch (error) {
      if (mounted) _showMessage('更新失败：${_message(error)}');
    }
  }

  Future<void> _confirmUnbind() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('解除绑定'),
        content: const Text('解绑后数据仍会保留，也可以重新绑定。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('确认解绑'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await ref.read(coupleProvider.notifier).unbind();
      if (mounted) _showMessage('已解绑');
    } catch (error) {
      if (mounted) _showMessage('解绑失败：${_message(error)}');
    }
  }

  Future<void> _handleLogout() async {
    if (!_beginOperation()) return;
    final authNotifier = ref.read(authProvider.notifier);
    final coupleNotifier = ref.read(coupleProvider.notifier);
    final pointsNotifier = ref.read(pointsProvider.notifier);
    final userNotifier = ref.read(userProvider.notifier);
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('退出登录'),
          content: const Text('确定要退出当前账号吗？'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('取消'),
            ),
            RomanticButton.primary(
              label: '确认退出',
              expanded: false,
              compact: true,
              onPressed: () => Navigator.pop(context, true),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
      setState(() => _logoutRunning = true);
      await authNotifier.logout();
      coupleNotifier.clear();
      pointsNotifier.clear();
      userNotifier.clear();
    } catch (error) {
      if (mounted) _showMessage('退出失败：${_message(error)}');
    } finally {
      _endOperation();
    }
  }

  bool _beginOperation() {
    if (_operationRunning) return false;
    if (mounted) {
      setState(() => _operationRunning = true);
    } else {
      _operationRunning = true;
    }
    return true;
  }

  void _endOperation() {
    if (!_operationRunning) return;
    if (mounted) {
      setState(() {
        _operationRunning = false;
        _logoutRunning = false;
      });
    } else {
      _operationRunning = false;
      _logoutRunning = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userProvider);
    final couple = ref.watch(coupleProvider);
    final points = ref.watch(pointsProvider);

    return AppPage(
      appBar: AppBar(title: const Text('我的')),
      onRefresh: _fetchData,
      shellBottomPadding: 104,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      appBarBodyOffset: 12,
      contentAlignment: Alignment.topCenter,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_loading && user == null)
            ContentState.loading(message: '正在加载个人资料')
          else ...[
            _ProfileCard(
              user: user,
              couple: _coupleResolved ? couple : null,
              coupleResolved: _coupleResolved,
              busy: _operationRunning,
              avatarLoading: _avatarRunning,
              onAvatarTap: _pickAndUploadAvatar,
              onNicknameTap: _editNickname,
            ),
            if (_loading) ...[
              const SizedBox(height: 16),
              ContentState.loading(message: '正在刷新个人资料'),
            ],
            if (_error != null) ...[
              const SizedBox(height: 16),
              ContentState.error(message: _error!, onRetry: _fetchData),
            ],
            if (_coupleResolved && couple != null) ...[
              const SizedBox(height: 16),
              _PointsCard(balance: points.balance),
              const SizedBox(height: 16),
              _EntryCard(
                icon: Icons.card_giftcard_rounded,
                iconLabel: '礼物',
                backgroundColor: AppColors.skySoft,
                foregroundColor: AppColors.sky,
                title: '我的礼物',
                onTap: () => context.push('/gift/exchanges'),
              ),
              const SizedBox(height: 12),
              _EntryCard(
                icon: Icons.calendar_month_rounded,
                iconLabel: '纪念日',
                backgroundColor: AppColors.lavenderSoft,
                foregroundColor: AppColors.lavender,
                title: '纪念日设置',
                onTap: _operationRunning ? null : _openAnniversarySettings,
              ),
            ],
            const SizedBox(height: 12),
            _EntryCard(
              icon: Icons.info_outline_rounded,
              iconLabel: '关于',
              backgroundColor: AppColors.mintSoft,
              foregroundColor: AppColors.mint,
              title: '关于 Romantic',
              onTap: () => context.push('/me/about'),
            ),
            const SizedBox(height: 28),
            RomanticButton.primary(
              label: '退出登录',
              onPressed: _operationRunning ? null : _handleLogout,
              loading: _logoutRunning,
            ),
          ],
        ],
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

enum _CoupleAction { anniversary, unbind }

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.user,
    required this.couple,
    required this.coupleResolved,
    required this.busy,
    required this.avatarLoading,
    required this.onAvatarTap,
    required this.onNicknameTap,
  });

  final User? user;
  final CoupleInfo? couple;
  final bool coupleResolved;
  final bool busy;
  final bool avatarLoading;
  final VoidCallback onAvatarTap;
  final VoidCallback onNicknameTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final nickname = user?.nickname.isNotEmpty == true
        ? user!.nickname
        : '未设置昵称';
    return RomanticCard(
      margin: EdgeInsets.zero,
      child: Row(
        children: [
          Tooltip(
            message: '更换头像',
            child: Semantics(
              button: true,
              label: '更换头像',
              child: InkWell(
                onTap: busy ? null : onAvatarTap,
                borderRadius: BorderRadius.circular(32),
                child: Stack(
                  children: [
                    _Avatar(url: user?.avatar ?? '', loading: avatarLoading),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 22,
                        height: 22,
                        decoration: const BoxDecoration(
                          color: AppColors.card,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.camera_alt_rounded,
                          size: 14,
                          color: AppColors.strawberryDeep,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Tooltip(
                  message: '修改昵称',
                  child: Semantics(
                    button: true,
                    label: '修改昵称',
                    child: InkWell(
                      onTap: busy ? null : onNicknameTap,
                      borderRadius: BorderRadius.circular(8),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 48),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                nickname,
                                style: theme.textTheme.headlineMedium,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(
                              Icons.edit_rounded,
                              size: 16,
                              color: AppColors.muted,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  !coupleResolved
                      ? '正在确认情侣关系'
                      : couple == null
                      ? '还没有绑定 TA'
                      : '已和 TA 绑定 ${_daysTogether(couple!)} 天',
                  style: theme.textTheme.bodyLarge,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NicknameDialog extends StatefulWidget {
  const _NicknameDialog({required this.initialValue});
  final String initialValue;

  @override
  State<_NicknameDialog> createState() => _NicknameDialogState();
}

class _NicknameDialogState extends State<_NicknameDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isNotEmpty) Navigator.pop(context, text);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('修改昵称'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 20,
        textInputAction: TextInputAction.done,
        decoration: const InputDecoration(labelText: '昵称'),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('取消'),
        ),
        FilledButton(onPressed: _submit, child: const Text('保存')),
      ],
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.url, this.loading = false});
  final String url;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.strawberrySoft,
        border: Border.all(color: AppColors.strawberry, width: 2),
        image: url.isEmpty
            ? null
            : DecorationImage(
                image: NetworkImage(_imageUrl(url)),
                fit: BoxFit.cover,
              ),
      ),
      child: loading
          ? const Padding(
              padding: EdgeInsets.all(18),
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : url.isEmpty
          ? const Icon(
              Icons.person_rounded,
              color: AppColors.strawberryDeep,
              size: 31,
            )
          : null,
    );
  }
}

class _PointsCard extends StatelessWidget {
  const _PointsCard({required this.balance});
  final int balance;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return RomanticCard(
      margin: EdgeInsets.zero,
      child: Row(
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
            child: const Icon(Icons.toll_rounded, color: AppColors.honeyDeep),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('积分账户', style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Text('任务奖励和礼物兑换', style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text('$balance', style: theme.textTheme.displayLarge),
        ],
      ),
    );
  }
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({
    required this.icon,
    required this.iconLabel,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String iconLabel;
  final Color backgroundColor;
  final Color foregroundColor;
  final String title;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return RomanticCard(
      margin: EdgeInsets.zero,
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 74),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(17),
                ),
                child: Icon(icon, color: foregroundColor, size: 23),
              ),
              const SizedBox(width: 16),
              Expanded(child: Text(title, style: theme.textTheme.titleMedium)),
              const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}

String _imageUrl(String raw) => raw.startsWith('http')
    ? raw
    : '${AppConfig.apiBaseUrl}${raw.startsWith('/') ? '' : '/'}$raw';

DateTime _date(String raw) => DateTime.parse(raw).toLocal();

int _daysTogether(CoupleInfo couple) {
  final start = _date(couple.anniversary ?? couple.boundAt);
  final now = DateTime.now().toLocal();
  final startDate = DateTime(start.year, start.month, start.day);
  final today = DateTime(now.year, now.month, now.day);
  return today.difference(startDate).inDays.clamp(0, 1 << 30) + 1;
}

String _message(Object error) =>
    error.toString().replaceFirst('Exception: ', '');
