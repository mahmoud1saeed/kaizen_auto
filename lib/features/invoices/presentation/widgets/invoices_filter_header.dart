import 'package:flutter/material.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_enums.dart';
import 'package:kaizen_auto/features/invoices/presentation/widgets/invoice_segmented_toggle.dart';
import 'package:kaizen_auto/features/invoices/presentation/widgets/invoices_payment_status_filter_row.dart';
import 'package:kaizen_auto/features/invoices/presentation/widgets/invoices_summary_banner.dart';

import '../controllers/invoices_list/invoices_list_state.dart';

/// Filter controls, summary banner, and search input header for invoices list.
class InvoicesFilterHeader extends StatelessWidget {
  const InvoicesFilterHeader({
    super.key,
    required this.typeFilter,
    required this.paymentStatusFilter,
    required this.activeCount,
    required this.totalAmount,
    required this.remainingAmount,
    required this.searchController,
    required this.onTypeFilterChanged,
    required this.onPaymentStatusChanged,
    required this.onSearchChanged,
    required this.onClearSearch,
  });

  final InvoiceTypeFilter typeFilter;
  final InvoicePaymentStatus? paymentStatusFilter;
  final int activeCount;
  final double totalAmount;
  final double remainingAmount;
  final TextEditingController searchController;
  final ValueChanged<InvoiceTypeFilter> onTypeFilterChanged;
  final ValueChanged<InvoicePaymentStatus?> onPaymentStatusChanged;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.pageMargin,
        AppSpacing.gutterLg,
        AppSpacing.pageMargin,
        AppSpacing.gutterMd,
      ),
      child: Column(
        children: [
          InvoiceSegmentedToggle<InvoiceTypeFilter>(
            options: const [
              InvoiceToggleOption(value: InvoiceTypeFilter.all, label: 'الكل'),
              InvoiceToggleOption(value: InvoiceTypeFilter.sale, label: 'بيع'),
              InvoiceToggleOption(
                value: InvoiceTypeFilter.purchase,
                label: 'شراء',
              ),
            ],
            selectedValue: typeFilter,
            onChanged: onTypeFilterChanged,
          ),
          const SizedBox(height: AppSpacing.gutterMd),
          InvoicesPaymentStatusFilterRow(
            selectedStatus: paymentStatusFilter,
            onSelect: onPaymentStatusChanged,
          ),
          const SizedBox(height: AppSpacing.gutterMd),
          InvoicesSummaryBanner(
            typeFilter: typeFilter,
            activeCount: activeCount,
            totalAmount: totalAmount,
            remainingAmount: remainingAmount,
          ),
          const SizedBox(height: AppSpacing.gutterMd),
          TextField(
            controller: searchController,
            onChanged: onSearchChanged,
            decoration: InputDecoration(
              hintText: 'ابحث برقم الفاتورة أو اسم العميل/المورد...',
              prefixIcon: const Icon(Icons.search, size: 20),
              suffixIcon: searchController.text.isEmpty
                  ? null
                  : IconButton(
                      onPressed: onClearSearch,
                      icon: const Icon(Icons.clear, size: 18),
                    ),
              filled: true,
              fillColor: AppColors.crispWhite,
              contentPadding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.gutterLg,
                vertical: AppSpacing.gutterMd,
              ),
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
                borderSide: const BorderSide(color: AppColors.deepSlateNavy),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
