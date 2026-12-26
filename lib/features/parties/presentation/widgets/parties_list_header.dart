import 'package:flutter/material.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/core/widgets/date_range_filter_bar.dart';
import 'package:kaizen_auto/features/parties/domain/entities/party_enums.dart';
import 'package:kaizen_auto/features/parties/presentation/widgets/parties_segmented_tabs.dart';
import 'package:kaizen_auto/features/parties/presentation/widgets/party_summary_banner.dart';

/// Top header sliver for the Accounts list screen containing party type tabs,
/// date range filter, total balance banner, and search field.
class PartiesListHeader extends StatelessWidget {
  const PartiesListHeader({
    required this.activeType,
    required this.dateFilter,
    required this.totalRemainingBalance,
    required this.hasSearchQuery,
    required this.searchController,
    required this.onTypeSelected,
    required this.onDateFilterChanged,
    required this.onSearchChanged,
    required this.onClearSearch,
    super.key,
  });

  final LedgerPartyType activeType;
  final DateRangeFilter dateFilter;
  final double totalRemainingBalance;
  final bool hasSearchQuery;
  final TextEditingController searchController;
  final ValueChanged<LedgerPartyType> onTypeSelected;
  final ValueChanged<DateRangeFilter> onDateFilterChanged;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;

  @override
  Widget build(BuildContext context) {
    final isCustomers = activeType == LedgerPartyType.customer;

    return SliverPadding(
      padding: const EdgeInsets.only(
        top: AppSpacing.gutterLg,
        bottom: AppSpacing.gutterLg,
      ),
      sliver: SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pageMargin,
              ),
              child: PartiesSegmentedTabs<LedgerPartyType>(
                firstValue: LedgerPartyType.customer,
                firstLabel: LedgerPartyType.customer.pluralArabicLabel,
                secondValue: LedgerPartyType.supplier,
                secondLabel: LedgerPartyType.supplier.pluralArabicLabel,
                selectedValue: activeType,
                onSelected: onTypeSelected,
              ),
            ),
            const SizedBox(height: AppSpacing.gutterLg),
            DateRangeFilterBar(
              value: dateFilter,
              onChanged: onDateFilterChanged,
            ),
            const SizedBox(height: AppSpacing.gutterLg),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pageMargin,
              ),
              child: PartySummaryBanner(
                title: activeType.summaryTitle,
                periodCaption: dateFilter.periodCaption,
                amount: totalRemainingBalance,
                icon: isCustomers ? Icons.trending_up : Icons.trending_down,
              ),
            ),
            const SizedBox(height: AppSpacing.gutterLg),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pageMargin,
              ),
              child: TextField(
                controller: searchController,
                onChanged: onSearchChanged,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'ابحث بالاسم أو رقم الهاتف...',
                  prefixIcon: const Icon(
                    Icons.search,
                    size: 20,
                    color: AppColors.onSurfaceVariant,
                  ),
                  suffixIcon: hasSearchQuery
                      ? IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          tooltip: 'مسح البحث',
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shape: const CircleBorder(),
                          ),
                          onPressed: onClearSearch,
                        )
                      : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
