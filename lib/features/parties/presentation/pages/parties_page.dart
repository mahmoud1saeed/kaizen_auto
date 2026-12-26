import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/date_range_filter_bar.dart';
import '../../domain/entities/party_entity.dart';
import '../../domain/entities/party_enums.dart';
import '../controllers/parties_list/parties_list_cubit.dart';
import '../controllers/parties_list/parties_list_state.dart';
import '../widgets/parties_segmented_tabs.dart';
import '../widgets/party_card.dart';
import '../widgets/party_form_dialog.dart';
import '../widgets/party_summary_banner.dart';
import '../widgets/record_payment_sheet.dart';

/// Main Accounts (`الحسابات`) ledger screen matching `kaizen_auto_5`.
class PartiesPage extends StatefulWidget {
  const PartiesPage({super.key});

  @override
  State<PartiesPage> createState() => _PartiesPageState();
}

class _PartiesPageState extends State<PartiesPage> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openAddPartyDialog(LedgerPartyType activeType) async {
    final cubit = context.read<PartiesListCubit>();
    final saved = await showPartyFormDialog(
      context: context,
      initialType: activeType,
      onSubmit: cubit.addParty,
    );
    if (!mounted || !saved) return;
    _showSnack('تم إضافة الحساب بنجاح');
  }

  Future<void> _openQuickSettleSheet(PartyEntity party) async {
    final cubit = context.read<PartiesListCubit>();
    final openInvoices = await cubit.getOpenInvoices(party.id);
    if (!mounted) return;
    if (openInvoices.isEmpty) {
      _showSnack('لا توجد فواتير مفتوحة مستحقة لهذا الحساب', isError: true);
      return;
    }

    final saved = await showRecordPaymentSheet(
      context: context,
      party: party,
      openInvoices: openInvoices,
      onSubmit: cubit.recordPayment,
    );
    if (!mounted || !saved) return;
    _showSnack('تم تسجيل دفعة السداد بنجاح');
  }

  void _openPartyDetails(PartyEntity party, DateRangeFilter filter) {
    final queryParams = <String, String>{};
    if (!filter.isAll) {
      queryParams['preset'] = filter.preset.name;
      if (filter.startDate != null) {
        queryParams['start'] = filter.startDate!.toIso8601String();
      }
      if (filter.endDate != null) {
        queryParams['end'] = filter.endDate!.toIso8601String();
      }
    }

    context.pushNamed(
      AppRoutes.partyDetailsName,
      pathParameters: {'id': party.id.toString()},
      queryParameters: queryParams,
    );
  }

  void _showSnack(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? AppColors.crimson : AppColors.deepSlateNavy,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PartiesListCubit, PartiesListState>(
      builder: (context, state) {
        final cubit = context.read<PartiesListCubit>();
        final filtered = state.filteredParties;
        final isCustomers = state.activeType == LedgerPartyType.customer;

        return Scaffold(
          appBar: AppBar(
            titleSpacing: AppSpacing.pageMargin,
            title: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.deepSlateNavy,
                    borderRadius: AppRadii.cardMd,
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.account_balance_wallet_outlined,
                    size: 20,
                    color: AppColors.crispWhite,
                  ),
                ),
                const SizedBox(width: AppSpacing.gutterSm),
                const Text('الحسابات'),
              ],
            ),
            actions: [
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  end: AppSpacing.pageMargin,
                ),
                child: IconButton(
                  onPressed: () => _openAddPartyDialog(state.activeType),
                  tooltip: 'إضافة طرف',
                  icon: const Icon(Icons.person_add_outlined, size: 20),
                ),
              ),
            ],
          ),
          body: CustomScrollView(
            slivers: [
              SliverPadding(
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
                          selectedValue: state.activeType,
                          onSelected: cubit.setActiveType,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.gutterLg),
                      DateRangeFilterBar(
                        value: state.dateFilter,
                        onChanged: cubit.setDateFilter,
                      ),
                      const SizedBox(height: AppSpacing.gutterLg),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.pageMargin,
                        ),
                        child: PartySummaryBanner(
                          title: state.activeType.summaryTitle,
                          periodCaption: state.dateFilter.periodCaption,
                          amount: state.totalRemainingBalance,
                          icon: isCustomers
                              ? Icons.trending_up
                              : Icons.trending_down,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.gutterLg),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.pageMargin,
                        ),
                        child: TextField(
                          controller: _searchController,
                          onChanged: cubit.setSearchQuery,
                          textInputAction: TextInputAction.search,
                          decoration: InputDecoration(
                            hintText: 'ابحث بالاسم أو رقم الهاتف...',
                            prefixIcon: const Icon(
                              Icons.search,
                              size: 20,
                              color: AppColors.onSurfaceVariant,
                            ),
                            suffixIcon: state.hasSearchQuery
                                ? IconButton(
                                    icon: const Icon(Icons.close, size: 18),
                                    tooltip: 'مسح البحث',
                                    style: IconButton.styleFrom(
                                      backgroundColor: Colors.transparent,
                                      shape: const CircleBorder(),
                                    ),
                                    onPressed: () {
                                      _searchController.clear();
                                      cubit.clearSearch();
                                    },
                                  )
                                : null,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              ..._buildContentSlivers(context, state, filtered),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _buildContentSlivers(
    BuildContext context,
    PartiesListState state,
    List<PartyLedgerSummary> filtered,
  ) {
    final cubit = context.read<PartiesListCubit>();

    if (state.status == PartiesListStatus.loading && state.parties.isEmpty) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }

    if (state.status == PartiesListStatus.error && state.parties.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _FeedbackView(
            icon: Icons.error_outline,
            iconColor: AppColors.crimson,
            title: state.errorMessage ?? 'حدث خطأ أثناء تحميل الحسابات',
            actionLabel: 'إعادة المحاولة',
            onAction: cubit.retry,
          ),
        ),
      ];
    }

    if (filtered.isEmpty) {
      final isSearching = state.hasSearchQuery;
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _FeedbackView(
            icon: isSearching
                ? Icons.search_off_outlined
                : Icons.people_outline,
            title: isSearching
                ? 'لا توجد نتائج مطابقة للبحث'
                : 'لا يوجد ${state.activeType.pluralArabicLabel} مسجلون بعد',
            subtitle: isSearching
                ? 'جرّب البحث باسم آخر أو رقم هاتف مختلف'
                : 'أضف حساباً جديداً لمتابعة الفواتير والأرصدة والدفعات',
            actionLabel: isSearching ? 'مسح البحث' : 'إضافة حساب',
            onAction: isSearching
                ? () {
                    _searchController.clear();
                    cubit.clearSearch();
                  }
                : () => _openAddPartyDialog(state.activeType),
          ),
        ),
      ];
    }

    return [
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageMargin),
        sliver: SliverList.separated(
          itemCount: filtered.length,
          separatorBuilder: (_, _) =>
              const SizedBox(height: AppSpacing.gutterSm),
          itemBuilder: (context, index) {
            final item = filtered[index];
            return PartyCard(
              summary: item,
              onTap: () => _openPartyDetails(item.party, state.dateFilter),
              onSettlePayment: () => _openQuickSettleSheet(item.party),
            );
          },
        ),
      ),
    ];
  }
}

class _FeedbackView extends StatelessWidget {
  const _FeedbackView({
    required this.icon,
    required this.title,
    required this.actionLabel,
    required this.onAction,
    this.subtitle,
    this.iconColor = AppColors.onSurfaceVariant,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String? subtitle;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.section),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: AppColors.surfaceMuted,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 28, color: iconColor),
          ),
          const SizedBox(height: AppSpacing.gutterMd),
          Text(
            title,
            style: theme.textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          if (subtitle != null) ...[
            const SizedBox(height: AppSpacing.gutterXs),
            Text(
              subtitle!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
          const SizedBox(height: AppSpacing.gutterLg),
          OutlinedButton(onPressed: onAction, child: Text(actionLabel)),
        ],
      ),
    );
  }
}
