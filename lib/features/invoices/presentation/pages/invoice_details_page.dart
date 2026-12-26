import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/invoice_entity.dart';
import '../../domain/entities/invoice_enums.dart';
import '../../domain/entities/invoice_failure.dart';
import '../controllers/invoice_details/invoice_details_cubit.dart';
import '../controllers/invoice_details/invoice_details_state.dart';
import '../utils/invoice_formatters.dart';
import '../widgets/invoice_status_badge.dart';
import 'package:kaizen_auto/features/invoices/presentation/widgets/share_invoice_pdf_button.dart';
import '../widgets/invoices_empty_state.dart';

/// Invoice Details screen with atomic Void/Cancel action.
class InvoiceDetailsPage extends StatelessWidget {
  const InvoiceDetailsPage({super.key});

  Future<void> _confirmVoid(BuildContext context, InvoiceEntity invoice) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('إلغاء الفاتورة'),
        content: Text(
          invoice.type == InvoiceDirection.sale
              ? 'هل أنت متأكد من إلغاء فاتورة البيع ${invoice.invoiceNumber}؟ '
                    'سيتم وسم الفاتورة كملغاة وإرجاع الكميات المباعة للمخزون وتسجيل حركة إلغاء.'
              : 'هل أنت متأكد من إلغاء فاتورة الشراء ${invoice.invoiceNumber}؟ '
                    'سيتم وسم الفاتورة كملغاة وخصم الكميات المشتراة من المخزون وتسجيل حركة إلغاء.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('تراجع'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.crimson,
              foregroundColor: AppColors.crispWhite,
            ),
            child: const Text('تأكيد الإلغاء'),
          ),
        ],
      ),
    );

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
                    if (invoice.isVoided) ...[
                      Container(
                        padding: const EdgeInsetsDirectional.all(
                          AppSpacing.gutterMd,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.crimsonTint,
                          borderRadius: AppRadii.cardLg,
                          border: Border.all(
                            color: AppColors.crimson.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.cancel_outlined,
                              color: AppColors.crimsonText,
                              size: 20,
                            ),
                            const SizedBox(width: AppSpacing.gutterSm),
                            Expanded(
                              child: Text(
                                'هذه الفاتورة ملغاة وتم عكس تأثيرها على المخزون',
                                style: textTheme.labelMedium?.copyWith(
                                  color: AppColors.crimsonText,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.gutterMd),
                    ],

                    // Header info card
                    Container(
                      padding: const EdgeInsetsDirectional.all(
                        AppSpacing.gutterLg,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.crispWhite,
                        borderRadius: AppRadii.cardLg,
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Directionality(
                                textDirection: TextDirection.ltr,
                                child: Text(
                                  invoice.invoiceNumber,
                                  style: textTheme.headlineMedium?.copyWith(
                                    fontFamily: AppTypography.monoFontFamily,
                                    fontFeatures: AppTypography.tabularFeatures,
                                  ),
                                ),
                              ),
                              Wrap(
                                spacing: AppSpacing.gutterXs,
                                children: [
                                  InvoiceTypeBadge(type: invoice.type),
                                  InvoicePaymentStatusBadge(
                                    status: invoice.paymentStatus,
                                    isVoided: invoice.isVoided,
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.gutterMd),
                          const Divider(height: 1, color: AppColors.cardBorder),
                          const SizedBox(height: AppSpacing.gutterMd),
                          _DetailRow(
                            label: invoice.type == InvoiceDirection.sale
                                ? 'العميل'
                                : 'المورد',
                            value: invoice.displayPartyName,
                          ),
                          const SizedBox(height: AppSpacing.gutterSm),
                          _DetailRow(
                            label: 'التاريخ والوقت',
                            value: InvoiceFormatters.formatDateTime(
                              invoice.createdAt,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.gutterLg),

                    // Line items section
                    Text('الأصناف', style: textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.gutterSm),
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.crispWhite,
                        borderRadius: AppRadii.cardLg,
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Column(
                        children: [
                          for (var i = 0; i < details.items.length; i++) ...[
                            if (i > 0)
                              const Divider(
                                height: 1,
                                color: AppColors.cardBorder,
                              ),
                            Padding(
                              padding: const EdgeInsetsDirectional.all(
                                AppSpacing.gutterLg,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          details.items[i].productNameSnapshot,
                                          style: textTheme.titleSmall,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${InvoiceFormatters.formatQuantity(details.items[i].quantity)} × ${InvoiceFormatters.formatCurrency(details.items[i].unitPrice)}',
                                          style: textTheme.labelSmall?.copyWith(
                                            fontFeatures:
                                                AppTypography.tabularFeatures,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    InvoiceFormatters.formatCurrency(
                                      details.items[i].lineTotal,
                                    ),
                                    style: textTheme.titleSmall?.copyWith(
                                      fontFeatures:
                                          AppTypography.tabularFeatures,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.gutterLg),

                    // Totals breakdown card
                    Container(
                      padding: const EdgeInsetsDirectional.all(
                        AppSpacing.gutterLg,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.crispWhite,
                        borderRadius: AppRadii.cardLg,
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Column(
                        children: [
                          _DetailRow(
                            label: 'المجموع الفرعي',
                            value: InvoiceFormatters.formatCurrency(
                              invoice.subtotal,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.gutterSm),
                          _DetailRow(
                            label: 'الخصم',
                            value: InvoiceFormatters.formatCurrency(
                              invoice.discount,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.gutterMd),
                          const Divider(height: 1, color: AppColors.cardBorder),
                          const SizedBox(height: AppSpacing.gutterMd),
                          _DetailRow(
                            label: 'الإجمالي النهائي',
                            value: InvoiceFormatters.formatCurrency(
                              invoice.total,
                            ),
                            emphasize: true,
                          ),
                          const SizedBox(height: AppSpacing.gutterSm),
                          _DetailRow(
                            label: 'المدفوع',
                            value: InvoiceFormatters.formatCurrency(
                              invoice.paidAmount,
                            ),
                            valueColor: AppColors.emeraldText,
                          ),
                          const SizedBox(height: AppSpacing.gutterSm),
                          _DetailRow(
                            label: 'المتبقي',
                            value: InvoiceFormatters.formatCurrency(
                              invoice.remainingAmount,
                            ),
                            valueColor: invoice.remainingAmount > 0
                                ? AppColors.crimsonText
                                : AppColors.onSurfaceVariant,
                          ),
                        ],
                      ),
                    ),

                    if (details.payments.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.gutterLg),
                      Text('الدفعات المسجلة', style: textTheme.titleMedium),
                      const SizedBox(height: AppSpacing.gutterSm),
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.crispWhite,
                          borderRadius: AppRadii.cardLg,
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Column(
                          children: [
                            for (
                              var i = 0;
                              i < details.payments.length;
                              i++
                            ) ...[
                              if (i > 0)
                                const Divider(
                                  height: 1,
                                  color: AppColors.cardBorder,
                                ),
                              Padding(
                                padding: const EdgeInsetsDirectional.all(
                                  AppSpacing.gutterLg,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            details.payments[i].note ??
                                                'دفعة مسجلة',
                                            style: textTheme.titleSmall,
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            InvoiceFormatters.formatDateTime(
                                              details.payments[i].paidAt,
                                            ),
                                            style: textTheme.labelSmall
                                                ?.copyWith(
                                                  fontFeatures: AppTypography
                                                      .tabularFeatures,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      InvoiceFormatters.formatCurrency(
                                        details.payments[i].amount,
                                      ),
                                      style: textTheme.titleSmall?.copyWith(
                                        color: AppColors.emeraldText,
                                        fontFeatures:
                                            AppTypography.tabularFeatures,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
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

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.emphasize = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool emphasize;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: emphasize
              ? textTheme.titleMedium
              : textTheme.bodyMedium?.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
        ),
        const SizedBox(width: AppSpacing.gutterMd),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: (emphasize ? textTheme.headlineMedium : textTheme.titleSmall)
                ?.copyWith(
                  color: valueColor,
                  fontFeatures: AppTypography.tabularFeatures,
                ),
          ),
        ),
      ],
    );
  }
}
