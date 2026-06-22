import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../providers/couple_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/app_page.dart';
import '../../widgets/page_header.dart';
import '../../widgets/romantic_button.dart';
import '../../widgets/romantic_card.dart';

class BindScreen extends ConsumerStatefulWidget {
  const BindScreen({super.key});

  @override
  ConsumerState<BindScreen> createState() => _BindScreenState();
}

class _BindScreenState extends ConsumerState<BindScreen> {
  String _activeTab = 'invite';
  String _inviteCode = '';
  String _inviteExpiresAt = '';
  bool _loading = false;

  final _inviteCodeController = TextEditingController();
  final _inviteCodeFocusNode = FocusNode();

  String get _inputCode => _inviteCodeController.text;

  @override
  void dispose() {
    _inviteCodeController.dispose();
    _inviteCodeFocusNode.dispose();
    super.dispose();
  }

  Future<void> _handleGenerateInvite() async {
    final coupleNotifier = ref.read(coupleProvider.notifier);
    setState(() => _loading = true);
    try {
      final result = await coupleNotifier.generateInvite();
      if (!mounted) return;
      setState(() {
        _inviteCode = result.inviteCode;
        _inviteExpiresAt = result.expiresAt;
      });
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('生成邀请码失败: $error')));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _handleCopy() async {
    if (_inviteCode.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: _inviteCode));
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('已复制')));
    }
  }

  Future<void> _handleBind() async {
    if (_inputCode.length != 6) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('请输入6位邀请码')));
      return;
    }
    setState(() => _loading = true);
    try {
      await ref.read(coupleProvider.notifier).bind(_inputCode);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('绑定成功')));
        context.go('/');
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('绑定失败: $error')));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String get _formattedExpires {
    if (_inviteExpiresAt.isEmpty) return '';
    final date = DateTime.tryParse(_inviteExpiresAt);
    if (date == null) return '';
    return '${date.month}月${date.day}日 ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppPage(
      appBar: AppBar(title: const Text('情侣绑定')),
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
      appBarBodyOffset: 12,
      contentAlignment: Alignment.topCenter,
      child: Column(
        children: [
          PageHeader(
            eyebrow: '只需要一步，把两个人连在一起',
            title: '邀请或接受邀请',
            titleStyle: theme.textTheme.headlineLarge?.copyWith(fontSize: 26),
          ),
          const SizedBox(height: 18),
          _SegmentedControl(
            activeTab: _activeTab,
            onChanged: (value) => setState(() => _activeTab = value),
          ),
          const SizedBox(height: 20),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: _activeTab == 'invite'
                ? _buildInviteTab()
                : _buildAcceptTab(),
          ),
          const SizedBox(height: 30),
          Text(
            '绑定后可一起完成任务、兑换礼物',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildInviteTab() {
    final theme = Theme.of(context);
    return Column(
      key: const ValueKey('invite-tab'),
      children: [
        Container(
          width: 76,
          height: 76,
          decoration: BoxDecoration(
            color: AppColors.strawberrySoft,
            borderRadius: BorderRadius.circular(28),
          ),
          child: const Icon(
            Icons.favorite_rounded,
            color: AppColors.strawberry,
            size: 36,
          ),
        ),
        const SizedBox(height: 22),
        Text('邀请 TA 一起', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 10),
        Text(
          '生成邀请码，分享给你的另一半',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge,
        ),
        const SizedBox(height: 28),
        RomanticCard(
          margin: EdgeInsets.zero,
          padding: const EdgeInsets.all(22),
          child: _inviteCode.isEmpty
              ? Column(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: AppColors.honeySoft,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Icon(
                        Icons.mail_outline_rounded,
                        color: AppColors.honeyDeep,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      '创建你们的专属邀请码',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '邀请码仅用于绑定当前情侣关系',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 24),
                    RomanticButton.primary(
                      label: '生成邀请码',
                      loading: _loading,
                      onPressed: _loading ? null : _handleGenerateInvite,
                      icon: Icons.auto_awesome_rounded,
                    ),
                  ],
                )
              : _buildGeneratedInvite(),
        ),
      ],
    );
  }

  Widget _buildGeneratedInvite() {
    final theme = Theme.of(context);
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.cream0,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.line),
          ),
          child: QrImageView(
            data: _inviteCode,
            version: QrVersions.auto,
            size: 148,
            eyeStyle: const QrEyeStyle(color: AppColors.strawberryDeep),
            dataModuleStyle: const QrDataModuleStyle(
              color: AppColors.strawberryDeep,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text('邀请码', style: theme.textTheme.bodySmall),
        const SizedBox(height: 8),
        FittedBox(
          child: Text(
            _inviteCode,
            style: theme.textTheme.headlineMedium?.copyWith(
              color: AppColors.strawberryDeep,
              letterSpacing: 7,
            ),
          ),
        ),
        if (_formattedExpires.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text('有效期至 $_formattedExpires', style: theme.textTheme.bodySmall),
        ],
        const SizedBox(height: 24),
        RomanticButton.primary(
          label: '复制邀请码',
          onPressed: _handleCopy,
          icon: Icons.copy_rounded,
        ),
        const SizedBox(height: 14),
        RomanticButton.secondary(
          label: '重新生成',
          loading: _loading,
          onPressed: _loading ? null : _handleGenerateInvite,
        ),
      ],
    );
  }

  Widget _buildAcceptTab() {
    final theme = Theme.of(context);
    return Column(
      key: const ValueKey('accept-tab'),
      children: [
        Container(
          width: 76,
          height: 76,
          decoration: BoxDecoration(
            color: AppColors.mintSoft,
            borderRadius: BorderRadius.circular(28),
          ),
          child: const Icon(
            Icons.link_rounded,
            color: AppColors.mintDeep,
            size: 36,
          ),
        ),
        const SizedBox(height: 22),
        Text('接受邀请', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 10),
        Text(
          '输入对方的邀请码完成绑定',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge,
        ),
        const SizedBox(height: 28),
        RomanticCard(
          margin: EdgeInsets.zero,
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  const gap = 6.0;
                  final fieldWidth = mathMin(
                    48,
                    (constraints.maxWidth - gap * 5) / 6,
                  );
                  return Semantics(
                    key: const ValueKey('invite-code-input-semantics'),
                    container: true,
                    label: '6位邀请码',
                    value: _inputCode,
                    textField: true,
                    onTap: () => _focusCodeAt(_inputCode.length),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned.fill(
                          child: ExcludeSemantics(
                            child: Opacity(
                              opacity: 0.01,
                              child: TextField(
                                key: const ValueKey('invite-code-input'),
                                controller: _inviteCodeController,
                                focusNode: _inviteCodeFocusNode,
                                maxLength: 6,
                                keyboardType: TextInputType.text,
                                textCapitalization:
                                    TextCapitalization.characters,
                                autocorrect: false,
                                enableSuggestions: false,
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                    RegExp(r'[a-zA-Z0-9]'),
                                  ),
                                  LengthLimitingTextInputFormatter(6),
                                  _UpperCaseTextFormatter(),
                                ],
                                decoration: const InputDecoration(
                                  counterText: '',
                                ),
                                onChanged: (_) => setState(() {}),
                              ),
                            ),
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(6, (index) {
                            final value = index < _inputCode.length
                                ? _inputCode[index]
                                : '';
                            final active =
                                _inviteCodeFocusNode.hasFocus &&
                                _inviteCodeController.selection.baseOffset ==
                                    index;
                            return Padding(
                              padding: EdgeInsets.only(
                                right: index == 5 ? 0 : gap,
                              ),
                              child: Semantics(
                                key: ValueKey('invite-code-semantics-$index'),
                                container: true,
                                label: '邀请码第${index + 1}位，共6位',
                                value: value,
                                sortKey: OrdinalSortKey(index.toDouble()),
                                readOnly: true,
                                child: GestureDetector(
                                  key: ValueKey('invite-code-cell-$index'),
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => _focusCodeAt(index),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 150),
                                    width: fieldWidth,
                                    height: 58,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: value.isNotEmpty
                                          ? AppColors.strawberrySoft
                                          : AppColors.cream0,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: active || value.isNotEmpty
                                            ? AppColors.strawberry
                                            : AppColors.line,
                                        width: active ? 2 : 1,
                                      ),
                                    ),
                                    child: Text(
                                      value,
                                      style: theme.textTheme.titleLarge
                                          ?.copyWith(
                                            color: AppColors.strawberryDeep,
                                          ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 26),
              RomanticButton.primary(
                label: '确认绑定',
                loading: _loading,
                onPressed: _loading ? null : _handleBind,
                icon: Icons.favorite_rounded,
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _focusCodeAt(int index) {
    _inviteCodeFocusNode.requestFocus();
    final offset = index < _inputCode.length ? index : _inputCode.length;
    _inviteCodeController.selection = TextSelection.collapsed(offset: offset);
    setState(() {});
  }
}

class _UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return newValue.copyWith(text: newValue.text.toUpperCase());
  }
}

class _SegmentedControl extends StatelessWidget {
  final String activeTab;
  final ValueChanged<String> onChanged;

  const _SegmentedControl({required this.activeTab, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: AppColors.cream0,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.line),
        boxShadow: AppColors.softShadowMd,
      ),
      child: Row(
        children: [
          _segment(context, 'invite', '邀请对方'),
          _segment(context, 'accept', '接受邀请'),
        ],
      ),
    );
  }

  Widget _segment(BuildContext context, String value, String label) {
    final active = activeTab == value;
    return Expanded(
      child: Semantics(
        button: true,
        selected: active,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            key: ValueKey('bind-segment-$value'),
            onTap: () => onChanged(value),
            borderRadius: BorderRadius.circular(20),
            child: AnimatedContainer(
              key: active ? ValueKey('bind-segment-$value-active') : null,
              duration: const Duration(milliseconds: 180),
              constraints: const BoxConstraints(minHeight: 48),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: active ? AppColors.primaryGradient : null,
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: active ? AppColors.cream0 : AppColors.muted,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

double mathMin(double a, double b) => a < b ? a : b;
