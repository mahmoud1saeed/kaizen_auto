import 'package:flutter/material.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/features/parties/domain/entities/party_entity.dart';
import 'package:kaizen_auto/features/parties/presentation/widgets/payment_invoice_selector.dart';
import 'package:kaizen_auto/features/parties/presentation/widgets/record_payment_form_fields.dart';

/// Stateless form body for the record payment bottom sheet.
class RecordPaymentSheetBody extends StatelessWidget {
  const RecordPaymentSheetBody({
    required this.formKey,
    required this.partyName,
    required this.isInvoiceLocked,
    required this.openInvoices,
    required this.selectedInvoice,
    required this.amountController,
    required this.noteController,
    required this.isSaving,
    required this.amountValidator,
    required this.onClose,
    required this.onInvoiceChanged,
    required this.onFillFullRemaining,
    required this.onSave,
    this.errorMessage,
    super.key,
  });

  final GlobalKey<FormState> formKey;
  final String partyName;
  final bool isInvoiceLocked;
  final List<PartyInvoiceSummary> openInvoices;
  final PartyInvoiceSummary selectedInvoice;
  final TextEditingController amountController;
  final TextEditingController noteController;
  final bool isSaving;
  final FormFieldValidator<String> amountValidator;
  final VoidCallback onClose;
  final ValueChanged<int?> onInvoiceChanged;
  final VoidCallback onFillFullRemaining;
  final VoidCallback onSave;
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final maxAmount = selectedInvoice.remainingAmount;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.pageMargin,
        AppSpacing.gutterMd,
        AppSpacing.pageMargin,
        AppSpacing.gutterLg + bottomInset,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              RecordPaymentHeader(
                partyName: partyName,
                isSaving: isSaving,
                onClose: onClose,
              ),
              const SizedBox(height: AppSpacing.gutterLg),
              PaymentInvoiceSelector(
                isLocked: isInvoiceLocked,
                openInvoices: openInvoices,
                selectedInvoice: selectedInvoice,
                onChanged: onInvoiceChanged,
              ),
              const SizedBox(height: AppSpacing.gutterMd),
              PaymentRemainingBanner(maxAmount: maxAmount),
              const SizedBox(height: AppSpacing.gutterMd),
              RecordPaymentFormFields(
                amountController: amountController,
                noteController: noteController,
                maxAmount: maxAmount,
                isSaving: isSaving,
                amountValidator: amountValidator,
                onFillFullRemaining: onFillFullRemaining,
                errorMessage: errorMessage,
              ),
              const SizedBox(height: AppSpacing.gutterLg),
              FilledButton(
                onPressed: isSaving ? null : onSave,
                child: isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.crispWhite,
                        ),
                      )
                    : const Text('تأكيد السداد'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
