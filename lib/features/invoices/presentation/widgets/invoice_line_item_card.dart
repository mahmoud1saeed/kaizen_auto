import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/invoice_enums.dart';
import '../controllers/create_invoice/create_invoice_state.dart';
import '../utils/invoice_formatters.dart';

/// Editable invoice line item card matching `kaizen_auto_4/buy bill.png`.
class InvoiceLineItemCard extends StatefulWidget {
  const InvoiceLineItemCard({
    required this.item,
    required this.invoiceType,
    required this.priceSyncRevision,
    required this.onStepQuantity,
    required this.onUnitPriceChanged,
    required this.onRemove,
    super.key,
  });

  final DraftInvoiceItem item;
  final InvoiceDirection invoiceType;
  final int priceSyncRevision;
  final ValueChanged<double> onStepQuantity;
  final ValueChanged<double> onUnitPriceChanged;
  final VoidCallback onRemove;

  @override
  State<InvoiceLineItemCard> createState() => _InvoiceLineItemCardState();
}

class _InvoiceLineItemCardState extends State<InvoiceLineItemCard> {
  late final TextEditingController _priceController;
  final _priceFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _priceController = TextEditingController(
      text: InvoiceFormatters.formatInputNumber(widget.item.unitPrice),
    );
  }

  @override
  void didUpdateWidget(covariant InvoiceLineItemCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.priceSyncRevision != widget.priceSyncRevision) {
      final nextText = InvoiceFormatters.formatInputNumber(
        widget.item.unitPrice,
      );
      if (_priceController.text != nextText) {
        _priceController.text = nextText;
      }
    }
  }

  @override
  void dispose() {
    _priceController.dispose();
    _priceFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final exceedsStock = widget.item.exceedsStockFor(widget.invoiceType);

    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpacing.gutterLg),
      decoration: BoxDecoration(
        color: AppColors.crispWhite,
        borderRadius: AppRadii.cardLg,
        border: Border.all(
          color: exceedsStock ? AppColors.crimson : AppColors.cardBorder,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.item.productName,
                      style: textTheme.titleSmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'المتاح بالمخزون: ${InvoiceFormatters.formatQuantity(widget.item.availableStock)}',
                      style: textTheme.labelSmall?.copyWith(
                        color: exceedsStock
                            ? AppColors.crimsonText
                            : AppColors.onSurfaceVariant,
                        fontFeatures: AppTypography.tabularFeatures,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: widget.onRemove,
                tooltip: 'حذف الصنف',
                visualDensity: VisualDensity.compact,
                icon: const Icon(
                  Icons.delete_outline,
                  size: 20,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.gutterMd),
          Row(
            children: [
              _StepperButton(
                icon: Icons.remove,
                tooltip: 'إنقاص الكمية',
                onTap: () => widget.onStepQuantity(-1),
              ),
              SizedBox(
                width: 32,
                child: Text(
                  InvoiceFormatters.formatQuantity(widget.item.quantity),
                  textAlign: TextAlign.center,
                  style: textTheme.titleSmall?.copyWith(
                    fontFeatures: AppTypography.tabularFeatures,
                  ),
                ),
              ),
              _StepperButton(
                icon: Icons.add,
                tooltip: 'زيادة الكمية',
                onTap: () => widget.onStepQuantity(1),
              ),
              const Spacer(),
              SizedBox(
                width: 92,
                child: TextField(
                  controller: _priceController,
                  focusNode: _priceFocusNode,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(
                    fontFeatures: AppTypography.tabularFeatures,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: '0',
                    contentPadding: const EdgeInsetsDirectional.symmetric(
                      horizontal: AppSpacing.gutterSm,
                      vertical: AppSpacing.gutterXs + 2,
                    ),
                    filled: true,
                    fillColor: AppColors.coolOffWhite,
                    border: OutlineInputBorder(
                      borderRadius: AppRadii.cardSm,
                      borderSide: const BorderSide(color: AppColors.cardBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: AppRadii.cardSm,
                      borderSide: const BorderSide(color: AppColors.cardBorder),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: AppRadii.cardSm,
                      borderSide: const BorderSide(
                        color: AppColors.deepSlateNavy,
                      ),
                    ),
                  ),
                  onChanged: (raw) {
                    final parsed = InvoiceFormatters.parseOptionalNumber(raw);
                    widget.onUnitPriceChanged(parsed ?? 0);
                  },
                ),
              ),
              const SizedBox(width: AppSpacing.gutterXs),
              Text('ج.م', style: textTheme.labelSmall),
              const SizedBox(width: AppSpacing.gutterMd),
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 74),
                child: Text(
                  InvoiceFormatters.formatCurrency(widget.item.lineTotal),
                  textAlign: TextAlign.end,
                  style: textTheme.titleSmall?.copyWith(
                    fontFeatures: AppTypography.tabularFeatures,
                  ),
                ),
              ),
            ],
          ),
          if (exceedsStock) ...[
            const SizedBox(height: AppSpacing.gutterSm),
            Container(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.gutterSm,
                vertical: AppSpacing.gutterXs,
              ),
              decoration: BoxDecoration(
                color: AppColors.crimsonTint,
                borderRadius: AppRadii.cardSm,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    size: 15,
                    color: AppColors.crimsonText,
                  ),
                  const SizedBox(width: AppSpacing.gutterXs),
                  Flexible(
                    child: Text(
                      'الكمية المطلوبة أكبر من المتاح في المخزون',
                      style: textTheme.labelSmall?.copyWith(
                        color: AppColors.crimsonText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.surfaceMuted,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.cardSm,
          side: const BorderSide(color: AppColors.cardBorder, width: 1),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadii.cardSm,
          child: SizedBox(
            width: 32,
            height: 32,
            child: Icon(icon, size: 16, color: AppColors.deepSlateNavy),
          ),
        ),
      ),
    );
  }
}
