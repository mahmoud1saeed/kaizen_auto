import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_entity.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_failure.dart';
import 'package:kaizen_auto/features/invoices/presentation/controllers/invoice_details/invoice_details_cubit.dart';
import 'package:kaizen_auto/features/invoices/presentation/controllers/invoice_details/invoice_details_state.dart';
import 'package:kaizen_auto/features/invoices/presentation/widgets/invoice_details_header_card.dart';
import 'package:kaizen_auto/features/invoices/presentation/widgets/invoice_details_items_card.dart';
import 'package:kaizen_auto/features/invoices/presentation/widgets/invoice_details_payments_card.dart';
import 'package:kaizen_auto/features/invoices/presentation/widgets/invoice_details_totals_card.dart';
import 'package:kaizen_auto/features/invoices/presentation/widgets/invoices_empty_state.dart';
import 'package:kaizen_auto/features/invoices/presentation/widgets/share_invoice_pdf_button.dart';
import 'package:kaizen_auto/features/invoices/presentation/widgets/void_invoice_dialog.dart';

/// Invoice Details screen with atomic Void/Cancel action.
class InvoiceDetailsPage extends StatelessWidget {
  const InvoiceDetailsPage({super.key});

  Future<void> _confirmVoid(BuildContext context, InvoiceEntity invoice) async {
    final confirmed = await VoidInvoiceDialog.show(context, invoice);
    if (confirmed != true || !context.mounted) return;
    final result = await context.read<InvoiceDetailsCubit>().voidInvoice();
    if (!context.mounted) return;

    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    switch (result) {
      case InvoiceSuccess():
        messenger.showSnackBar(
          const SnackBar(
            content: Text('تم إلغاء الفاتورة وعكس حركات المخزون بنجاح'),
            backgroundColor: AppColors.deepSlateNavy,
          ),
        );
      case InvoiceError(:final failure):
        messenger.showSnackBar(
          SnackBar(
            content: Text(failure.message),
            backgroundColor: AppColors.crimsonText,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsetsDirectional.only(start: AppSpacing.gutterSm),
          child: IconButton(
            tooltip: 'رجوع',
            onPressed: () => context.pop(),
            style: IconButton.styleFrom(
              backgroundColor: AppColors.crispWhite,
              side: const BorderSide(color: AppColors.cardBorder),
            ),
            icon: const Icon(Icons.arrow_back, size: 20),
          ),
        ),
        title: Text('تفاصيل الفاتورة', style: textTheme.headlineMedium),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.cardBorder),
        ),
      ),
      body: BlocBuilder<InvoiceDetailsCubit, InvoiceDetailsState>(
        builder: (context, state) {
          switch (state.status) {
            case InvoiceDetailsStatus.initial:
            case InvoiceDetailsStatus.loading:
              return const Center(child: CircularProgressIndicator());
            case InvoiceDetailsStatus.notFound:
              return InvoicesEmptyState(
                icon: Icons.receipt_long_outlined,
                title: 'الفاتورة غير موجودة',
                subtitle: 'تعذر العثور على الفاتورة المطلوبة',
                actionLabel: 'العودة',
                onAction: () => context.pop(),
              );
            case InvoiceDetailsStatus.error:
              return InvoicesEmptyState(
                icon: Icons.error_outline,
                title: 'حدث خطأ أثناء تحميل الفاتورة',
                subtitle: state.errorMessage ?? 'يرجى المحاولة مرة أخرى',
                actionLabel: 'إعادة المحاولة',
                onAction: () =>
                    context.read<InvoiceDetailsCubit>().startWatching(),
                isError: true,
              );
            case InvoiceDetailsStatus.loaded:
              final details = state.details!;
              final invoice = details.invoice;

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
                    InvoiceDetailsHeaderCard(invoice: invoice),
                    const SizedBox(height: AppSpacing.gutterLg),
                    InvoiceDetailsItemsCard(items: details.items),
                    const SizedBox(height: AppSpacing.gutterLg),
                    InvoiceDetailsTotalsCard(invoice: invoice),
                    if (details.payments.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.gutterLg),
                      InvoiceDetailsPaymentsCard(payments: details.payments),
                    ],
                    const SizedBox(height: AppSpacing.section),
                    ShareInvoicePdfButton(details: details),
                    if (!invoice.isVoided) ...[
                      const SizedBox(height: AppSpacing.gutterMd),
                      OutlinedButton.icon(
                        onPressed: state.isVoiding
                            ? null
                            : () => _confirmVoid(context, invoice),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.crimsonText,
                          backgroundColor: AppColors.crispWhite,
                          side: const BorderSide(color: AppColors.crimson),
                          padding: const EdgeInsetsDirectional.symmetric(
                            vertical: AppSpacing.gutterMd,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: AppRadii.cardMd,
                          ),
                        ),
                        icon: state.isVoiding
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.crimsonText,
                                ),
                              )
                            : const Icon(Icons.cancel_outlined, size: 20),
                        label: const Text('إلغاء الفاتورة'),
                      ),
                    ],
                  ],
                ),
              );
          }
        },
      ),
    );
  }
}
