import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kaizen_auto/core/routing/app_routes.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_enums.dart';
import 'package:kaizen_auto/features/invoices/presentation/controllers/invoices_list/invoices_list_cubit.dart';
import 'package:kaizen_auto/features/invoices/presentation/controllers/invoices_list/invoices_list_state.dart';
import 'package:kaizen_auto/features/invoices/presentation/widgets/invoices_empty_state.dart';
import 'package:kaizen_auto/features/invoices/presentation/widgets/invoices_filter_header.dart';
import 'package:kaizen_auto/features/invoices/presentation/widgets/invoices_list_content.dart';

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
          return Column(
            children: [
              InvoicesFilterHeader(
                typeFilter: state.typeFilter,
                paymentStatusFilter: state.paymentStatusFilter,
                activeCount: state.activeFilteredCount,
                totalAmount: state.activeFilteredTotal,
                remainingAmount: state.activeFilteredRemaining,
                searchController: _searchController,
                onTypeFilterChanged: cubit.setTypeFilter,
                onPaymentStatusChanged: cubit.setPaymentStatusFilter,
                onSearchChanged: cubit.setSearchQuery,
                onClearSearch: () {
                  _searchController.clear();
                  cubit.setSearchQuery('');
                },
              ),
              Expanded(
                child: InvoicesListContent(
                  invoices: state.filteredInvoices,
                  hasActiveFilters: state.hasActiveFilters,
                  onClearFilters: _clearFilters,
                  onCreateInvoice: () => _openCreateInvoice(state.typeFilter),
                  onSelectInvoice: (invoice) => context.pushNamed(
                    AppRoutes.invoiceDetailsName,
                    pathParameters: {'id': '${invoice.id}'},
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
