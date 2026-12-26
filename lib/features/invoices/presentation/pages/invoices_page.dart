import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/invoice_enums.dart';
import '../controllers/invoices_list/invoices_list_cubit.dart';
import '../controllers/invoices_list/invoices_list_state.dart';
import '../utils/invoice_formatters.dart';
import '../widgets/invoice_list_card.dart';
import '../widgets/invoice_segmented_toggle.dart';
import '../widgets/invoices_empty_state.dart';

/// Invoices list screen (`الفواتير`) styled after `kaizen_auto_5/prices.png`.
class InvoicesPage extends StatefulWidget {
  const InvoicesPage({super.key});

  @override
  State<InvoicesPage> createState() => _InvoicesPageState();
}

class _InvoicesPageState extends State<InvoicesPage> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openCreateInvoice(InvoiceTypeFilter filter) {
    final initialType = filter == InvoiceTypeFilter.purchase
        ? InvoiceDirection.purchase
        : InvoiceDirection.sale;
    context.pushNamed(
      AppRoutes.invoiceCreateName,
      queryParameters: {'type': initialType.name},
    );
  }

  void _clearFilters() {
    _searchController.clear();
    context.read<InvoicesListCubit>().clearFilters();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.deepSlateNavy,
                borderRadius: AppRadii.cardMd,
              ),
              child: const Icon(
                Icons.receipt_long,
                size: 20,
                color: AppColors.crispWhite,
              ),
            ),
            const SizedBox(width: AppSpacing.gutterSm),
            Text('الفواتير', style: textTheme.headlineMedium),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: AppSpacing.gutterSm),
            child: IconButton(
              tooltip: 'الإعدادات',
              onPressed: () => context.pushNamed(AppRoutes.settingsName),
              style: IconButton.styleFrom(
                backgroundColor: AppColors.crispWhite,
                side: const BorderSide(color: AppColors.cardBorder),
              ),
              icon: const Icon(Icons.settings_outlined, size: 20),
            ),
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.cardBorder),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: BlocBuilder<InvoicesListCubit, InvoicesListState>(
        buildWhen: (prev, curr) => prev.typeFilter != curr.typeFilter,
        builder: (context, state) => FloatingActionButton.extended(
          heroTag: 'invoices_create_fab',
          onPressed: () => _openCreateInvoice(state.typeFilter),
          backgroundColor: AppColors.automotiveAmber,
          foregroundColor: AppColors.onAmber,
          elevation: 0,
          focusElevation: 0,
          hoverElevation: 0,
          highlightElevation: 0,
          shape: const StadiumBorder(
            side: BorderSide(color: AppColors.cardBorder, width: 1),
          ),
          label: Text(
            '+ فاتورة جديدة',
            style: textTheme.labelLarge?.copyWith(color: AppColors.onAmber),
          ),
        ),
      ),
      body: BlocBuilder<InvoicesListCubit, InvoicesListState>(
        builder: (context, state) {
          if (state.status == InvoicesListStatus.initial ||
              state.status == InvoicesListStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.status == InvoicesListStatus.error) {
            return InvoicesEmptyState(
              icon: Icons.error_outline,
              title: 'حدث خطأ أثناء تحميل الفواتير',
              subtitle: state.errorMessage ?? 'يرجى المحاولة مرة أخرى',
              actionLabel: 'إعادة المحاولة',
              onAction: () => context.read<InvoicesListCubit>().retry(),
              isError: true,
            );
          }

          final cubit = context.read<InvoicesListCubit>();
          final filtered = state.filteredInvoices;

          return Column(
            children: [
              Padding(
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
                        InvoiceToggleOption(
                          value: InvoiceTypeFilter.all,
                          label: 'الكل',
                        ),
                        InvoiceToggleOption(
                          value: InvoiceTypeFilter.sale,
                          label: 'بيع',
                        ),
                        InvoiceToggleOption(
                          value: InvoiceTypeFilter.purchase,
                          label: 'شراء',
                        ),
                      ],
                      selectedValue: state.typeFilter,
                      onChanged: cubit.setTypeFilter,
                    ),
                    const SizedBox(height: AppSpacing.gutterMd),
                    _PaymentStatusFilterRow(
                      selectedStatus: state.paymentStatusFilter,
                      onSelect: cubit.setPaymentStatusFilter,
                    ),
                    const SizedBox(height: AppSpacing.gutterMd),
                    _InvoicesSummaryBanner(
                      typeFilter: state.typeFilter,
                      activeCount: state.activeFilteredCount,
                      totalAmount: state.activeFilteredTotal,
                      remainingAmount: state.activeFilteredRemaining,
                    ),
                    const SizedBox(height: AppSpacing.gutterMd),
                    TextField(
                      controller: _searchController,
                      onChanged: cubit.setSearchQuery,
                      decoration: InputDecoration(
                        hintText: 'ابحث برقم الفاتورة أو اسم العميل/المورد...',
                        prefixIcon: const Icon(Icons.search, size: 20),
                        suffixIcon: _searchController.text.isEmpty
                            ? null
                            : IconButton(
                                onPressed: () {
                                  _searchController.clear();
                                  cubit.setSearchQuery('');
                                },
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
                          borderSide: const BorderSide(
                            color: AppColors.cardBorder,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: AppRadii.cardMd,
                          borderSide: const BorderSide(
                            color: AppColors.cardBorder,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: AppRadii.cardMd,
                          borderSide: const BorderSide(
                            color: AppColors.deepSlateNavy,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? state.hasActiveFilters
                          ? InvoicesEmptyState(
                              icon: Icons.search_off_outlined,
                              title: 'لا توجد فواتير مطابقة',
                              subtitle:
                                  'جرّب تغيير البحث أو إزالة الفلاتر المحددة',
                              actionLabel: 'مسح الفلاتر',
                              onAction: _clearFilters,
                            )
                          : InvoicesEmptyState(
                              icon: Icons.receipt_long_outlined,
                              title: 'لا توجد فواتير بعد',
                              subtitle: 'ابدأ بإنشاء أول فاتورة بيع أو شراء من زر + فاتورة جديدة',
                              actionLabel: '+ فاتورة جديدة',
                              onAction: () =>
                                  _openCreateInvoice(state.typeFilter),
                            )
                    : ListView.separated(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          AppSpacing.pageMargin,
                          AppSpacing.gutterXs,
                          AppSpacing.pageMargin,
                          96,
                        ),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.gutterSm),
                        itemBuilder: (context, index) {
                          final invoice = filtered[index];
                          return InvoiceListCard(
                            invoice: invoice,
                            onTap: () => context.pushNamed(
                              AppRoutes.invoiceDetailsName,
                              pathParameters: {'id': '${invoice.id}'},
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _PaymentStatusFilterRow extends StatelessWidget {
  const _PaymentStatusFilterRow({
    required this.selectedStatus,
    required this.onSelect,
  });

  final InvoicePaymentStatus? selectedStatus;
  final ValueChanged<InvoicePaymentStatus?> onSelect;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _FilterPill(
            label: 'الكل',
            isSelected: selectedStatus == null,
            onTap: () => onSelect(null),
          ),
          const SizedBox(width: AppSpacing.gutterSm),
          for (final status in InvoicePaymentStatus.values) ...[
            _FilterPill(
              label: status.shortArabicLabel,
              isSelected: selectedStatus == status,
              onTap: () => onSelect(status),
            ),
            if (status != InvoicePaymentStatus.values.last)
              const SizedBox(width: AppSpacing.gutterSm),
          ],
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: isSelected ? AppColors.automotiveAmber : AppColors.crispWhite,
      shape: StadiumBorder(
        side: BorderSide(
          color: isSelected ? AppColors.automotiveAmber : AppColors.cardBorder,
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.gutterLg,
            vertical: AppSpacing.gutterXs,
          ),
          child: Center(
            child: Text(
              label,
              style: textTheme.labelMedium?.copyWith(
                color: isSelected
                    ? AppColors.crispWhite
                    : AppColors.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InvoicesSummaryBanner extends StatelessWidget {
  const _InvoicesSummaryBanner({
    required this.typeFilter,
    required this.activeCount,
    required this.totalAmount,
    required this.remainingAmount,
  });

  final InvoiceTypeFilter typeFilter;
  final int activeCount;
  final double totalAmount;
  final double remainingAmount;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final title = switch (typeFilter) {
      InvoiceTypeFilter.all => 'إجمالي الفواتير النشطة',
      InvoiceTypeFilter.sale => 'إجمالي فواتير البيع النشطة',
      InvoiceTypeFilter.purchase => 'إجمالي فواتير الشراء النشطة',
    };

    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpacing.gutterLg),
      decoration: BoxDecoration(
        color: AppColors.deepSlateNavy,
        borderRadius: AppRadii.cardLg,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.labelMedium?.copyWith(
                    color: AppColors.crispWhite.withValues(alpha: 0.9),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$activeCount فاتورة'
                  '${remainingAmount > 0 ? ' • متبقي ${InvoiceFormatters.formatCurrency(remainingAmount)}' : ''}',
                  style: textTheme.labelSmall?.copyWith(
                    color: AppColors.crispWhite.withValues(alpha: 0.7),
                    fontFeatures: AppTypography.tabularFeatures,
                  ),
                ),
                const SizedBox(height: AppSpacing.gutterXs),
                Text(
                  InvoiceFormatters.formatCurrency(totalAmount),
                  style: textTheme.displayMedium?.copyWith(
                    color: AppColors.crispWhite,
                    fontFeatures: AppTypography.tabularFeatures,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.crispWhite.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.trending_up,
              color: AppColors.crispWhite,
              size: 24,
            ),
          ),
        ],
      ),
    );
  }
}
