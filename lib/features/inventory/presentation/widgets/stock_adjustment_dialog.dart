import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/inventory_failure.dart';
import '../../domain/entities/product_entity.dart';
import '../utils/inventory_formatters.dart';

/// Quick stock adjustment dialog (`+/-` delta + optional note) that commits
/// atomically with a `stock_movements(type: 'adjustment')` row.
class StockAdjustmentDialog extends StatefulWidget {
  const StockAdjustmentDialog({
    required this.product,
    required this.initialDelta,
    required this.onConfirm,
    super.key,
  });

  final ProductEntity product;
  final double initialDelta;
  final Future<InventoryResult<void>> Function(double delta, String? note)
  onConfirm;

  static Future<bool> show(
    BuildContext context, {
    required ProductEntity product,
    required double initialDelta,
    required Future<InventoryResult<void>> Function(double delta, String? note)
    onConfirm,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => StockAdjustmentDialog(
        product: product,
        initialDelta: initialDelta,
        onConfirm: onConfirm,
      ),
    );
    return result ?? false;
  }

  @override
  State<StockAdjustmentDialog> createState() => _StockAdjustmentDialogState();
}

class _StockAdjustmentDialogState extends State<StockAdjustmentDialog> {
  late final TextEditingController _deltaController;
  final _noteController = TextEditingController();
  bool _submitting = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _deltaController = TextEditingController(
      text: InventoryFormatters.formatSignedDelta(widget.initialDelta),
    );
  }

  @override
  void dispose() {
    _deltaController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  double get _currentDelta =>
      InventoryFormatters.parseOptionalNumber(_deltaController.text) ?? 0;

  double get _resultingQuantity => widget.product.quantity + _currentDelta;

  void _stepDelta(int step) {
    final next = _currentDelta + step;
    setState(() {
      _deltaController.text = InventoryFormatters.formatSignedDelta(next);
      _errorText = null;
    });
  }

  Future<void> _submit() async {
    final delta = _currentDelta;
    if (delta == 0) {
      setState(() => _errorText = 'أدخل قيمة تعديل غير صفرية');
      return;
    }
    if (widget.product.quantity + delta < 0) {
      setState(() => _errorText = 'الكمية الجديدة لا يمكن أن تكون أقل من صفر');
      return;
    }

    setState(() {
      _submitting = true;
      _errorText = null;
    });

    final result = await widget.onConfirm(delta, _noteController.text);
    if (!mounted) return;
    switch (result) {
      case InventorySuccess():
        Navigator.of(context).pop(true);
      case InventoryError(:final failure):
        setState(() {
          _submitting = false;
          _errorText = failure.message;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final nextQty = _resultingQuantity;
    final isNegative = nextQty < 0;

    return AlertDialog(
      title: Text('تعديل المخزون', style: textTheme.headlineMedium),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.product.name, style: textTheme.titleSmall),
            const SizedBox(height: AppSpacing.gutterXs),
            Text(
              'الكمية الحالية: ${InventoryFormatters.formatQuantityBadge(widget.product.quantity)}',
              style: textTheme.labelMedium?.copyWith(
                fontFeatures: AppTypography.tabularFeatures,
              ),
            ),
            const SizedBox(height: AppSpacing.gutterLg),
            Text('قيمة التعديل (+ / -)', style: textTheme.labelMedium),
            const SizedBox(height: AppSpacing.gutterXs),
            Row(
              children: [
                _DialogStepButton(
                  icon: Icons.remove,
                  tooltip: 'إنقاص 1',
                  onTap: _submitting ? null : () => _stepDelta(-1),
                ),
                const SizedBox(width: AppSpacing.gutterSm),
                Expanded(
                  child: TextField(
                    controller: _deltaController,
                    enabled: !_submitting,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.ltr,
                    keyboardType: const TextInputType.numberWithOptions(
                      signed: true,
                      decimal: true,
                    ),
                    style: textTheme.titleMedium?.copyWith(
                      fontFeatures: AppTypography.tabularFeatures,
                    ),
                    onChanged: (_) => setState(() => _errorText = null),
                    decoration: const InputDecoration(
                      hintText: '+1 أو -1',
                      contentPadding: EdgeInsetsDirectional.symmetric(
                        horizontal: AppSpacing.gutterMd,
                        vertical: AppSpacing.gutterSm,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.gutterSm),
                _DialogStepButton(
                  icon: Icons.add,
                  tooltip: 'زيادة 1',
                  onTap: _submitting ? null : () => _stepDelta(1),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.gutterMd),
            Container(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.gutterMd,
                vertical: AppSpacing.gutterSm,
              ),
              decoration: BoxDecoration(
                color: isNegative
                    ? AppColors.crimsonTint
                    : AppColors.surfaceMuted,
                borderRadius: AppRadii.cardMd,
              ),
              child: Text(
                'الكمية بعد التعديل: ${InventoryFormatters.formatQuantityBadge(nextQty)}',
                textAlign: TextAlign.center,
                style: textTheme.labelMedium?.copyWith(
                  color: isNegative
                      ? AppColors.crimsonText
                      : AppColors.deepSlateNavy,
                  fontFeatures: AppTypography.tabularFeatures,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.gutterMd),
            Text('ملاحظة (اختياري)', style: textTheme.labelMedium),
            const SizedBox(height: AppSpacing.gutterXs),
            TextField(
              controller: _noteController,
              enabled: !_submitting,
              maxLines: 2,
              style: textTheme.bodyMedium,
              decoration: const InputDecoration(
                hintText: 'مثال: جرد دوري أو تالف...',
              ),
            ),
            if (_errorText != null) ...[
              const SizedBox(height: AppSpacing.gutterSm),
              Text(
                _errorText!,
                style: textTheme.labelSmall?.copyWith(
                  color: AppColors.crimsonText,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _submitting
              ? null
              : () => Navigator.of(context).pop(false),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          onPressed: _submitting ? null : _submit,
          child: _submitting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.crispWhite,
                  ),
                )
              : const Text('تأكيد التعديل'),
        ),
      ],
    );
  }
}

class _DialogStepButton extends StatelessWidget {
  const _DialogStepButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.surfaceMuted,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.cardMd,
          side: const BorderSide(color: AppColors.cardBorder, width: 1),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadii.cardMd,
          child: SizedBox(
            width: 42,
            height: 42,
            child: Icon(icon, size: 20, color: AppColors.deepSlateNavy),
          ),
        ),
      ),
    );
  }
}
