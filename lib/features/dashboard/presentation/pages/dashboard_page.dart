import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kaizen_auto/core/routing/app_routes.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/features/dashboard/presentation/controllers/dashboard_cubit.dart';
import 'package:kaizen_auto/features/dashboard/presentation/controllers/dashboard_state.dart';
import 'package:kaizen_auto/features/dashboard/presentation/widgets/dashboard_app_bar.dart';
import 'package:kaizen_auto/features/dashboard/presentation/widgets/dashboard_kpi_grid.dart';
import 'package:kaizen_auto/features/dashboard/presentation/widgets/dashboard_low_stock_section.dart';
import 'package:kaizen_auto/features/dashboard/presentation/widgets/dashboard_quick_actions.dart';
import 'package:kaizen_auto/features/dashboard/presentation/widgets/dashboard_recent_invoices_section.dart';
import 'package:kaizen_auto/features/inventory/domain/entities/inventory_failure.dart';
import 'package:kaizen_auto/features/inventory/presentation/widgets/product_form_sheet.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_enums.dart';
import 'package:kaizen_auto/features/updates/presentation/widgets/dashboard_update_checker.dart';

/// Home Dashboard screen (`الرئيسية`) matching `docs/ui_reference/kaizen_auto_1/`.
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  Future<void> _openQuickAddProduct(BuildContext context) async {
    final cubit = context.read<DashboardCubit>();
    if (cubit.categories.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('يرجى إضافة تصنيف أولاً من إعدادات المخزن'),
            backgroundColor: AppColors.deepSlateNavy,
          ),
        );
      context.pushNamed(AppRoutes.inventoryCategoriesName);
      return;
    }

    await ProductFormSheet.show(
      context,
      categories: cubit.categories,
      onSubmit: (input) async {
        final result = await cubit.addQuickProduct(input);
        if (result is InventorySuccess && context.mounted) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              const SnackBar(
                content: Text('تم إضافة الصنف بنجاح'),
                backgroundColor: AppColors.deepSlateNavy,
              ),
            );
        }
        return result;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return DashboardUpdateChecker(
      child: Scaffold(
        appBar: DashboardAppBar(
          onSettingsTap: () => context.pushNamed(AppRoutes.settingsName),
        ),
        body: BlocBuilder<DashboardCubit, DashboardState>(
          builder: (context, state) {
            switch (state.status) {
              case DashboardStatus.initial:
              case DashboardStatus.loading:
                return const Center(child: CircularProgressIndicator());
              case DashboardStatus.error:
                return Center(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.all(
                      AppSpacing.pageMargin,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: AppColors.crimsonText,
                          size: 40,
                        ),
                        const SizedBox(height: AppSpacing.gutterMd),
                        Text(
                          state.errorMessage ?? 'حدث خطأ أثناء تحميل البيانات',
                          style: textTheme.titleSmall,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppSpacing.gutterMd),
                        FilledButton(
                          onPressed: () =>
                              context.read<DashboardCubit>().startWatching(),
                          child: const Text('إعادة المحاولة'),
                        ),
                      ],
                    ),
                  ),
                );
              case DashboardStatus.loaded:
                final summary = state.summary!;
                return SingleChildScrollView(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    AppSpacing.pageMargin,
                    AppSpacing.gutterLg,
                    AppSpacing.pageMargin,
                    AppSpacing.section,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DashboardQuickActions(
                        onNewSale: () => context.pushNamed(
                          AppRoutes.invoiceCreateName,
                          queryParameters: {'type': InvoiceDirection.sale.name},
                        ),
                        onNewPurchase: () => context.pushNamed(
                          AppRoutes.invoiceCreateName,
                          queryParameters: {
                            'type': InvoiceDirection.purchase.name,
                          },
                        ),
                        onAddProduct: () => _openQuickAddProduct(context),
                      ),
                      const SizedBox(height: AppSpacing.gutterXl),
                      DashboardKpiGrid(
                        summary: summary,
                        onLowStockTap: () =>
                            context.goNamed(AppRoutes.inventoryName),
                        onAccountsTap: () =>
                            context.goNamed(AppRoutes.accountsName),
                      ),
                      const SizedBox(height: AppSpacing.gutterXl),
                      DashboardLowStockSection(
                        alerts: summary.lowStockAlerts,
                        onViewAll: () =>
                            context.goNamed(AppRoutes.inventoryName),
                      ),
                      const SizedBox(height: AppSpacing.gutterXl),
                      DashboardRecentInvoicesSection(
                        invoices: summary.recentInvoices,
                        onViewAll: () =>
                            context.goNamed(AppRoutes.invoicesName),
                        onInvoiceTap: (id) => context.pushNamed(
                          AppRoutes.invoiceDetailsName,
                          pathParameters: {'id': '$id'},
                        ),
                      ),
                    ],
                  ),
                );
            }
          },
        ),
      ),
    );
  }
}
