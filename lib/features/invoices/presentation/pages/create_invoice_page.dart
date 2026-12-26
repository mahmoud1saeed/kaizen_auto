import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/invoice_enums.dart';
import '../../domain/entities/invoice_failure.dart';
import '../controllers/create_invoice/create_invoice_cubit.dart';
import '../controllers/create_invoice/create_invoice_state.dart';
import '../utils/invoice_formatters.dart';
import '../widgets/invoice_line_item_card.dart';
import '../widgets/invoice_segmented_toggle.dart';
import '../widgets/invoices_empty_state.dart';
import '../widgets/payment_status_section.dart';
import '../widgets/product_picker_sheet.dart';
import '../widgets/quick_party_sheet.dart';

/// Create Invoice screen (`فاتورة جديدة`) matching `kaizen_auto_4/buy bill.png`.
class CreateInvoicePage extends StatefulWidget {
  const CreateInvoicePage({super.key});

  @override
  State<CreateInvoicePage> createState() => _CreateInvoicePageState();
}

class _CreateInvoicePageState extends State<CreateInvoicePage> {
  final _discountController = TextEditingController();
  final _paidAmountController = TextEditingController();

  @override
  void dispose() {
    _discountController.dispose();
    _paidAmountController.dispose();
    super.dispose();
  }

  void _showSnack(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError
              ? AppColors.crimsonText
              : AppColors.deepSlateNavy,
        ),
      );
  }

  Future<void> _openProductPicker(CreateInvoiceState state) async {
    final selected = await ProductPickerSheet.show(
      context,
      products: state.products,
      invoiceType: state.type,
    );
    if (selected == null || !mounted) return;
    context.read<CreateInvoiceCubit>().addProduct(selected);
  }

  Future<void> _openQuickPartySheet(CreateInvoiceState state) async {
    final cubit = context.read<CreateInvoiceCubit>();
    final created = await QuickPartySheet.show(
      context,
      partyType: state.type.partyType,
      onCreate: ({required name, phone, notes}) =>
          cubit.createQuickParty(name: name, phone: phone, notes: notes),
    );
    if (created != null && mounted) {
      _showSnack('تمت إضافة "${created.name}" واختياره');
    }
  }

  Future<void> _handleSave() async {
    FocusScope.of(context).unfocus();
    final result = await context.read<CreateInvoiceCubit>().saveInvoice();
    if (!mounted) return;

    switch (result) {
      case InvoiceSuccess(:final value):
        _showSnack('تم حفظ الفاتورة ${value.invoiceNumber} بنجاح');
        context.pushReplacementNamed(
          AppRoutes.invoiceDetailsName,
          pathParameters: {'id': '${value.id}'},
        );
      case InvoiceError(:final failure):
        _showSnack(failure.message, isError: true);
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
        title: Text('فاتورة جديدة', style: textTheme.headlineMedium),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.cardBorder),
        ),
      ),
      body: BlocBuilder<CreateInvoiceCubit, CreateInvoiceState>(
        builder: (context, state) {
          if (state.loadStatus == CreateInvoiceLoadStatus.initial ||
              state.loadStatus == CreateInvoiceLoadStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.loadStatus == CreateInvoiceLoadStatus.error) {
            return InvoicesEmptyState(
              icon: Icons.error_outline,
              title: 'تعذر تحميل بيانات الفاتورة',
              subtitle: state.errorMessage ?? 'يرجى المحاولة مرة أخرى',
              actionLabel: 'إعادة المحاولة',
              onAction: () => context.read<CreateInvoiceCubit>().startWatching(
                initialType: state.type,
              ),
              isError: true,
            );
          }

          final cubit = context.read<CreateInvoiceCubit>();
          final partyLabel = state.type == InvoiceDirection.sale
              ? 'العميل (إجباري للدفع الجزئي أو الآجل)'
              : 'المورد (إجباري للدفع الجزئي أو الآجل)';
          final noneLabel = state.type == InvoiceDirection.sale
              ? 'بدون عميل (بيع نقدي)'
              : 'بدون مورد (شراء نقدي)';
          final safePartyId =
              state.availableParties.any((p) => p.id == state.selectedPartyId)
              ? state.selectedPartyId
              : null;

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    AppSpacing.pageMargin,
                    AppSpacing.gutterLg,
                    AppSpacing.pageMargin,
                    AppSpacing.section,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Segmented toggle: فاتورة بيع | فاتورة شراء
                      InvoiceSegmentedToggle<InvoiceDirection>(
                        options: const [
                          InvoiceToggleOption(
                            value: InvoiceDirection.sale,
                            label: 'فاتورة بيع',
                          ),
                          InvoiceToggleOption(
                            value: InvoiceDirection.purchase,
                            label: 'فاتورة شراء',
                          ),
                        ],
                        selectedValue: state.type,
                        onChanged: cubit.setType,
                      ),
                      const SizedBox(height: AppSpacing.gutterLg),

                      // Party selector card
                      Container(
                        padding: const EdgeInsetsDirectional.all(
                          AppSpacing.gutterLg,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.crispWhite,
                          borderRadius: AppRadii.cardLg,
                          border: Border.all(
                            color: state.partyRequired && safePartyId == null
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
                                      'party-${state.type.name}-$safePartyId-${state.availableParties.length}',
                                    ),
                                    initialValue: safePartyId,
                                    isExpanded: true,
                                    decoration: InputDecoration(
                                      isDense: true,
                                      contentPadding:
                                          const EdgeInsetsDirectional.symmetric(
                                            horizontal: AppSpacing.gutterMd,
                                            vertical: AppSpacing.gutterMd,
                                          ),
                                      filled: true,
                                      fillColor: AppColors.crispWhite,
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
                                      for (final party
                                          in state.availableParties)
                                        DropdownMenuItem<int?>(
                                          value: party.id,
                                          child: Text(
                                            party.name,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                    ],
                                    onChanged: cubit.selectParty,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.gutterSm),
                                Tooltip(
                                  message: state.type == InvoiceDirection.sale
                                      ? 'إضافة عميل جديد'
                                      : 'إضافة مورد جديد',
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
                                      onTap: () => _openQuickPartySheet(state),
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
                            if (state.partyRequired && safePartyId == null) ...[
                              const SizedBox(height: AppSpacing.gutterXs + 2),
                              Text(
                                state.type == InvoiceDirection.sale
                                    ? 'يجب اختيار عميل لإتمام الدفع الجزئي أو الآجل'
                                    : 'يجب اختيار مورد لإتمام الدفع الجزئي أو الآجل',
                                style: textTheme.labelSmall?.copyWith(
                                  color: AppColors.amberText,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.gutterLg),

                      // Line items header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('الأصناف', style: textTheme.titleMedium),
                          OutlinedButton(
                            onPressed: () => _openProductPicker(state),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: AppColors.crispWhite,
                              foregroundColor: AppColors.deepSlateNavy,
                              side: const BorderSide(
                                color: AppColors.cardBorder,
                              ),
                              padding: const EdgeInsetsDirectional.symmetric(
                                horizontal: AppSpacing.gutterMd,
                                vertical: AppSpacing.gutterXs,
                              ),
                              minimumSize: const Size(0, 34),
                              shape: RoundedRectangleBorder(
                                borderRadius: AppRadii.cardMd,
                              ),
                            ),
                            child: Text(
                              '+ إضافة صنف',
                              style: textTheme.labelMedium?.copyWith(
                                color: AppColors.deepSlateNavy,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.gutterMd),

                      if (state.items.isEmpty)
                        Container(
                          padding: const EdgeInsetsDirectional.all(
                            AppSpacing.section,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.crispWhite,
                            borderRadius: AppRadii.cardLg,
                            border: Border.all(
                              color: AppColors.cardBorder,
                              width: 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.inventory_2_outlined,
                                size: 32,
                                color: AppColors.onSurfaceVariant,
                              ),
                              const SizedBox(height: AppSpacing.gutterSm),
                              Text(
                                'لم يتم إضافة أصناف بعد',
                                style: textTheme.titleSmall,
                              ),
                              const SizedBox(height: AppSpacing.gutterXs),
                              Text(
                                'اضغط "+ إضافة صنف" لاختيار منتجات من المخزون',
                                style: textTheme.bodyMedium?.copyWith(
                                  color: AppColors.onSurfaceVariant,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        )
                      else
                        Column(
                          children: [
                            for (var i = 0; i < state.items.length; i++) ...[
                              if (i > 0)
                                const SizedBox(height: AppSpacing.gutterSm),
                              InvoiceLineItemCard(
                                key: ValueKey(
                                  'line-${state.items[i].productId}',
                                ),
                                item: state.items[i],
                                invoiceType: state.type,
                                priceSyncRevision: state.priceSyncRevision,
                                onStepQuantity: (delta) =>
                                    cubit.stepItemQuantity(
                                      state.items[i].productId,
                                      delta,
                                    ),
                                onUnitPriceChanged: (price) =>
                                    cubit.updateItemUnitPrice(
                                      state.items[i].productId,
                                      price,
                                    ),
                                onRemove: () =>
                                    cubit.removeItem(state.items[i].productId),
                              ),
                            ],
                          ],
                        ),
                      const SizedBox(height: AppSpacing.gutterLg),

                      // Totals summary card
                      Container(
                        padding: const EdgeInsetsDirectional.all(
                          AppSpacing.gutterLg,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.crispWhite,
                          borderRadius: AppRadii.cardLg,
                          border: Border.all(
                            color: AppColors.cardBorder,
                            width: 1,
                          ),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'المجموع الفرعي',
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: AppColors.onSurfaceVariant,
                                  ),
                                ),
                                Text(
                                  InvoiceFormatters.formatCurrency(
                                    state.subtotal,
                                  ),
                                  style: textTheme.titleSmall?.copyWith(
                                    fontFeatures: AppTypography.tabularFeatures,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.gutterMd),
                            Row(
                              children: [
                                Text(
                                  'الخصم',
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: AppColors.onSurfaceVariant,
                                  ),
                                ),
                                const Spacer(),
                                SizedBox(
                                  width: 96,
                                  child: TextField(
                                    controller: _discountController,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                          decimal: true,
                                        ),
                                    textAlign: TextAlign.center,
                                    style: textTheme.bodyMedium?.copyWith(
                                      fontFeatures:
                                          AppTypography.tabularFeatures,
                                    ),
                                    decoration: InputDecoration(
                                      isDense: true,
                                      hintText: '0',
                                      contentPadding:
                                          const EdgeInsetsDirectional.symmetric(
                                            horizontal: AppSpacing.gutterSm,
                                            vertical: AppSpacing.gutterXs + 2,
                                          ),
                                      filled: true,
                                      fillColor: AppColors.coolOffWhite,
                                      border: OutlineInputBorder(
                                        borderRadius: AppRadii.cardSm,
                                        borderSide: const BorderSide(
                                          color: AppColors.cardBorder,
                                        ),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: AppRadii.cardSm,
                                        borderSide: const BorderSide(
                                          color: AppColors.cardBorder,
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: AppRadii.cardSm,
                                        borderSide: const BorderSide(
                                          color: AppColors.deepSlateNavy,
                                        ),
                                      ),
                                    ),
                                    onChanged: (raw) {
                                      final parsed =
                                          InvoiceFormatters.parseOptionalNumber(
                                            raw,
                                          );
                                      cubit.setDiscount(parsed ?? 0);
                                    },
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.gutterXs),
                                Text('ج.م', style: textTheme.labelSmall),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.gutterMd),
                            const Divider(
                              height: 1,
                              color: AppColors.cardBorder,
                            ),
                            const SizedBox(height: AppSpacing.gutterMd),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'الإجمالي النهائي',
                                  style: textTheme.titleMedium,
                                ),
                                Text(
                                  InvoiceFormatters.formatCurrency(state.total),
                                  style: textTheme.headlineMedium?.copyWith(
                                    fontFeatures: AppTypography.tabularFeatures,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.gutterLg),

                      // Payment status selector & partial payment details
                      PaymentStatusSection(
                        selectedStatus: state.paymentStatus,
                        paidAmountController: _paidAmountController,
                        remainingAmount: state.remainingAmount,
                        onStatusChanged: cubit.setPaymentStatus,
                        onPaidAmountChanged: cubit.setPaidAmount,
                      ),

                      if (state.errorMessage != null) ...[
                        const SizedBox(height: AppSpacing.gutterMd),
                        Container(
                          padding: const EdgeInsetsDirectional.all(
                            AppSpacing.gutterMd,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.crimsonTint,
                            borderRadius: AppRadii.cardMd,
                            border: Border.all(
                              color: AppColors.crimson.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.error_outline,
                                size: 18,
                                color: AppColors.crimsonText,
                              ),
                              const SizedBox(width: AppSpacing.gutterSm),
                              Expanded(
                                child: Text(
                                  state.errorMessage!,
                                  style: textTheme.labelMedium?.copyWith(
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
                ),
              ),

              // Sticky bottom CTA staying directly above the keyboard.
              Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: AppColors.crispWhite,
                  border: Border(
                    top: BorderSide(color: AppColors.cardBorder, width: 1),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: AppSpacing.pageMargin,
                      vertical: AppSpacing.gutterMd,
                    ),
                    child: FilledButton(
                      onPressed: state.isSubmitting ? null : _handleSave,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.deepSlateNavy,
                        foregroundColor: AppColors.crispWhite,
                        padding: const EdgeInsetsDirectional.symmetric(
                          vertical: AppSpacing.gutterMd + 2,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: AppRadii.cardMd,
                        ),
                      ),
                      child: state.isSubmitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.crispWhite,
                              ),
                            )
                          : Text(
                              'حفظ الفاتورة',
                              style: textTheme.labelLarge?.copyWith(
                                color: AppColors.crispWhite,
                              ),
                            ),
                    ),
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
