import 'package:flutter/material.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_enums.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_entity.dart';

/// Party dropdown and quick-add card on the create invoice screen.
class CreateInvoicePartyCard extends StatelessWidget {
  const CreateInvoicePartyCard({
    super.key,
    required this.invoiceType,
    required this.availableParties,
    required this.selectedPartyId,
    required this.partyRequired,
    required this.onSelectParty,
    required this.onAddParty,
  });

  final InvoiceDirection invoiceType;
  final List<InvoicePartyOption> availableParties;
  final int? selectedPartyId;
  final bool partyRequired;
  final ValueChanged<int?> onSelectParty;
  final VoidCallback onAddParty;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isSale = invoiceType == InvoiceDirection.sale;
    final partyLabel = isSale
        ? 'العميل (إجباري للدفع الجزئي أو الآجل)'
        : 'المورد (إجباري للدفع الجزئي أو الآجل)';
    final noneLabel = isSale ? 'بدون عميل (بيع نقدي)' : 'بدون مورد (شراء نقدي)';
    final safePartyId = availableParties.any((p) => p.id == selectedPartyId)
        ? selectedPartyId
        : null;
    final showRequiredWarning = partyRequired && safePartyId == null;

    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpacing.gutterLg),
      decoration: BoxDecoration(
        color: AppColors.crispWhite,
        borderRadius: AppRadii.cardLg,
        border: Border.all(
          color: showRequiredWarning
              ? AppColors.automotiveAmber
              : AppColors.cardBorder,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            partyLabel,
            style: textTheme.labelMedium?.copyWith(
              color: AppColors.deepSlateNavy,
            ),
          ),
          const SizedBox(height: AppSpacing.gutterSm),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<int?>(
                  key: ValueKey(
                    'party-${invoiceType.name}-$safePartyId-${availableParties.length}',
                  ),
                  initialValue: safePartyId,
                  isExpanded: true,
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: const EdgeInsetsDirectional.symmetric(
                      horizontal: AppSpacing.gutterMd,
                      vertical: AppSpacing.gutterMd,
                    ),
                    filled: true,
                    fillColor: AppColors.crispWhite,
                    border: OutlineInputBorder(
                      borderRadius: AppRadii.cardMd,
                      borderSide: const BorderSide(color: AppColors.cardBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: AppRadii.cardMd,
                      borderSide: const BorderSide(color: AppColors.cardBorder),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: AppRadii.cardMd,
                      borderSide: const BorderSide(
                        color: AppColors.deepSlateNavy,
                      ),
                    ),
                  ),
                  items: [
                    DropdownMenuItem<int?>(
                      value: null,
                      child: Text(
                        noneLabel,
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    for (final party in availableParties)
                      DropdownMenuItem<int?>(
                        value: party.id,
                        child: Text(
                          party.name,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: onSelectParty,
                ),
              ),
              const SizedBox(width: AppSpacing.gutterSm),
              Tooltip(
                message: isSale ? 'إضافة عميل جديد' : 'إضافة مورد جديد',
                child: Material(
                  color: AppColors.surfaceMuted,
                  shape: RoundedRectangleBorder(
                    borderRadius: AppRadii.cardMd,
                    side: const BorderSide(
                      color: AppColors.cardBorder,
                      width: 1,
                    ),
                  ),
                  child: InkWell(
                    onTap: onAddParty,
                    borderRadius: AppRadii.cardMd,
                    child: const SizedBox(
                      width: 44,
                      height: 44,
                      child: Icon(
                        Icons.add,
                        size: 20,
                        color: AppColors.deepSlateNavy,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (showRequiredWarning) ...[
            const SizedBox(height: AppSpacing.gutterXs + 2),
            Text(
              isSale
                  ? 'يجب اختيار عميل لإتمام الدفع الجزئي أو الآجل'
                  : 'يجب اختيار مورد لإتمام الدفع الجزئي أو الآجل',
              style: textTheme.labelSmall?.copyWith(color: AppColors.amberText),
            ),
          ],
        ],
      ),
    );
  }
}
