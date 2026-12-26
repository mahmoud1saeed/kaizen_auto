import 'package:flutter/material.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_enums.dart';
import 'package:kaizen_auto/features/invoices/presentation/controllers/create_invoice/create_invoice_cubit.dart';
import 'package:kaizen_auto/features/invoices/presentation/controllers/create_invoice/create_invoice_state.dart';
import 'package:kaizen_auto/features/invoices/presentation/widgets/create_invoice_items_section.dart';
import 'package:kaizen_auto/features/invoices/presentation/widgets/create_invoice_party_card.dart';
import 'package:kaizen_auto/features/invoices/presentation/widgets/create_invoice_save_bar.dart';
import 'package:kaizen_auto/features/invoices/presentation/widgets/create_invoice_totals_card.dart';
import 'package:kaizen_auto/features/invoices/presentation/widgets/invoice_segmented_toggle.dart';
import 'package:kaizen_auto/features/invoices/presentation/widgets/payment_status_section.dart';

/// Scrollable form body assembled on the create invoice screen.
class CreateInvoiceFormBody extends StatelessWidget {
  const CreateInvoiceFormBody({
    super.key,
    required this.state,
    required this.cubit,
    required this.discountController,
    required this.paidAmountController,
    required this.onAddParty,
    required this.onAddProduct,
    required this.onSave,
  });

  final CreateInvoiceState state;
  final CreateInvoiceCubit cubit;
  final TextEditingController discountController;
  final TextEditingController paidAmountController;
  final VoidCallback onAddParty;
  final VoidCallback onAddProduct;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.pageMargin,
              AppSpacing.gutterLg,
              AppSpacing.pageMargin,
              AppSpacing.section,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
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
                CreateInvoicePartyCard(
                  invoiceType: state.type,
                  availableParties: state.availableParties,
                  selectedPartyId: state.selectedPartyId,
                  partyRequired: state.partyRequired,
                  onSelectParty: cubit.selectParty,
                  onAddParty: onAddParty,
                ),
                const SizedBox(height: AppSpacing.gutterLg),
                CreateInvoiceItemsSection(
                  items: state.items,
                  invoiceType: state.type,
                  priceSyncRevision: state.priceSyncRevision,
                  onAddProduct: onAddProduct,
                  onStepQuantity: cubit.stepItemQuantity,
                  onUnitPriceChanged: cubit.updateItemUnitPrice,
                  onRemoveItem: cubit.removeItem,
                ),
                const SizedBox(height: AppSpacing.gutterLg),
                CreateInvoiceTotalsCard(
                  subtotal: state.subtotal,
                  total: state.total,
                  discountController: discountController,
                  onDiscountChanged: cubit.setDiscount,
                ),
                const SizedBox(height: AppSpacing.gutterLg),
                PaymentStatusSection(
                  selectedStatus: state.paymentStatus,
                  paidAmountController: paidAmountController,
                  remainingAmount: state.remainingAmount,
                  onStatusChanged: cubit.setPaymentStatus,
                  onPaidAmountChanged: cubit.setPaidAmount,
                ),
                if (state.errorMessage != null) ...[
                  const SizedBox(height: AppSpacing.gutterMd),
                  CreateInvoiceErrorBanner(message: state.errorMessage!),
                ],
              ],
            ),
          ),
        ),
        CreateInvoiceSaveBar(isSubmitting: state.isSubmitting, onSave: onSave),
      ],
    );
  }
}
