import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../models/gift.dart';
import '../../services/gift_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/app_page.dart';
import '../../widgets/page_header.dart';
import '../../widgets/romantic_button.dart';
import '../../widgets/romantic_card.dart';

class GiftCreateScreen extends ConsumerStatefulWidget {
  const GiftCreateScreen({super.key});

  @override
  ConsumerState<GiftCreateScreen> createState() => _GiftCreateScreenState();
}

class _GiftCreateScreenState extends ConsumerState<GiftCreateScreen> {
  final _service = GiftService();
  final _name = TextEditingController();
  final _description = TextEditingController();
  String? _imagePath;
  int _quantity = 1;
  bool _submitting = false;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final path = (await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      ))?.path;
      if (!mounted || path == null) return;
      setState(() => _imagePath = path);
    } catch (_) {
      if (mounted) _message('无法选择图片，请检查相册权限后重试');
    }
  }

  Future<void> _submit() async {
    if (_submitting) return;
    if (_name.text.trim().isEmpty) {
      _message('请输入礼物名称');
      return;
    }
    setState(() => _submitting = true);
    try {
      final image = _imagePath == null
          ? null
          : await _service.uploadImage(File(_imagePath!));
      await _service.createGift(
        CreateGiftParams(
          name: _name.text.trim(),
          description: _nullable(_description.text),
          image: image,
          quantity: _quantity,
        ),
      );
      if (!mounted) return;
      _message('创建成功');
      context.pop();
    } catch (error) {
      if (mounted) _message('创建失败: $error');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  String? _nullable(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  void _message(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppPage(
      appBar: AppBar(title: const Text('添加礼物')),
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      appBarBodyOffset: 12,
      contentAlignment: Alignment.topCenter,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PageHeader(eyebrow: '把一个小愿望放进礼物柜', title: '添加礼物'),
          const SizedBox(height: 22),
          RomanticCard(
            key: const ValueKey('gift-image-card'),
            margin: const EdgeInsets.only(bottom: 14),
            child: Semantics(
              button: true,
              label: _imagePath == null ? '上传礼物图片' : '更换礼物图片',
              child: InkWell(
                key: const ValueKey('gift-image-picker'),
                onTap: _pickImage,
                borderRadius: BorderRadius.circular(20),
                child: Row(
                  children: [
                    _imagePath == null
                        ? Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              color: AppColors.strawberrySoft,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: AppColors.strawberry.withValues(
                                  alpha: 0.12,
                                ),
                              ),
                            ),
                            child: const Icon(
                              Icons.add_photo_alternate_rounded,
                              color: AppColors.strawberry,
                              size: 32,
                            ),
                          )
                        : ClipRRect(
                            key: const ValueKey('gift-image-preview'),
                            borderRadius: BorderRadius.circular(24),
                            child: Image.file(
                              File(_imagePath!),
                              width: 72,
                              height: 72,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => const SizedBox(
                                width: 72,
                                height: 72,
                                child: Icon(Icons.broken_image_rounded),
                              ),
                            ),
                          ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _imagePath == null ? '上传礼物图片' : '更换礼物图片',
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text('建议正方形，画面清楚', style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.muted,
                    ),
                  ],
                ),
              ),
            ),
          ),
          RomanticCard(
            margin: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('礼物名称', style: theme.textTheme.bodySmall),
                const SizedBox(height: 8),
                TextField(
                  key: const ValueKey('gift-name-field'),
                  controller: _name,
                  maxLength: 100,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(hintText: '周末甜品券'),
                ),
                const SizedBox(height: 12),
                Text('描述', style: theme.textTheme.bodySmall),
                const SizedBox(height: 8),
                TextField(
                  key: const ValueKey('gift-description-field'),
                  controller: _description,
                  maxLength: 500,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    hintText: '写下兑换后会发生什么，别让 TA 猜。',
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: AppColors.skySoft,
                        borderRadius: BorderRadius.circular(17),
                        border: Border.all(
                          color: AppColors.sky.withValues(alpha: 0.12),
                        ),
                      ),
                      child: const Icon(
                        Icons.card_giftcard_rounded,
                        color: AppColors.sky,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text('库存数量', style: theme.textTheme.titleMedium),
                    ),
                    _QuantityButton(
                      key: const ValueKey('gift-quantity-remove'),
                      icon: Icons.remove_rounded,
                      semanticLabel: '减少库存数量',
                      enabled: _quantity > 1,
                      onTap: () => setState(() => _quantity--),
                    ),
                    SizedBox(
                      width: 64,
                      child: Text(
                        '$_quantity 件',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    _QuantityButton(
                      key: const ValueKey('gift-quantity-add'),
                      icon: Icons.add_rounded,
                      semanticLabel: '增加库存数量',
                      enabled: _quantity < 99,
                      onTap: () => setState(() => _quantity++),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          RomanticButton.primary(
            label: '保存礼物',
            icon: Icons.card_giftcard_rounded,
            loading: _submitting,
            onPressed: _submitting ? null : _submit,
          ),
        ],
      ),
    );
  }
}

class _QuantityButton extends StatelessWidget {
  final IconData icon;
  final String semanticLabel;
  final bool enabled;
  final VoidCallback onTap;

  const _QuantityButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel,
      child: IconButton(
        tooltip: semanticLabel,
        onPressed: enabled ? onTap : null,
        icon: Icon(icon),
        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      ),
    );
  }
}
