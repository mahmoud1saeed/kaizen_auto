import 'package:flutter/material.dart';
import 'package:kaizen_auto/features/parties/domain/entities/party_entity.dart';
import 'package:kaizen_auto/features/parties/presentation/utils/parties_formatters.dart';
import 'package:kaizen_auto/features/parties/presentation/widgets/record_payment_sheet_body.dart';

/// Opens the `"تسجيل دفعة سداد"` modal bottom sheet.
Future<bool> showRecordPaymentSheet({
  required BuildContext context,
  required PartyEntity party,
  required List<PartyInvoiceSummary> openInvoices,
  required Future<String?> Function(RecordPaymentInput input) onSubmit,
  PartyInvoiceSummary? initialInvoice,
}) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _RecordPaymentSheet(
      party: party,
      openInvoices: openInvoices,
      initialInvoice: initialInvoice,
      onSubmit: onSubmit,
    ),
  );
  return result ?? false;
}

class _RecordPaymentSheet extends StatefulWidget {
  const _RecordPaymentSheet({
    required this.party,
    required this.openInvoices,
    required this.onSubmit,
    this.initialInvoice,
  });

  final PartyEntity party;
  final List<PartyInvoiceSummary> openInvoices;
  final PartyInvoiceSummary? initialInvoice;
  final Future<String?> Function(RecordPaymentInput input) onSubmit;

  @override
  State<_RecordPaymentSheet> createState() => _RecordPaymentSheetState();
}

class _RecordPaymentSheetState extends State<_RecordPaymentSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  late PartyInvoiceSummary _selectedInvoice;
  bool _isSaving = false;
  String? _errorMessage;

  bool get _isInvoiceLocked => widget.initialInvoice != null;

  @override
  void initState() {
    super.initState();
    _selectedInvoice = widget.initialInvoice ?? widget.openInvoices.first;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  double? _parseAmount(String raw) {
    final normalized = raw.trim().replaceAll(',', '.');
    return double.tryParse(normalized);
  }

  void _fillFullRemaining() {
    _amountController.text = PartiesFormatters.formatInputAmount(
      _selectedInvoice.remainingAmount,
    );
    _formKey.currentState?.validate();
    setState(() => _errorMessage = null);
  }

  void _handleInvoiceChanged(int? selectedId) {
    if (selectedId == null) return;
    final next = widget.openInvoices.firstWhere((i) => i.id == selectedId);
    setState(() {
      _selectedInvoice = next;
      _errorMessage = null;
    });
    _formKey.currentState?.validate();
  }

  String? _validateAmount(String? value) {
    final maxAmount = _selectedInvoice.remainingAmount;
    final parsed = _parseAmount(value ?? '');
    if (parsed == null || parsed <= 0) {
      return 'أدخل مبلغاً أكبر من صفر';
    }
    if (parsed > maxAmount + 0.001) {
      return 'المبلغ يتجاوز المتبقي (${PartiesFormatters.formatCurrency(maxAmount)})';
    }
    return null;
  }

  Future<void> _handleSave() async {
    if (_isSaving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final amount = _parseAmount(_amountController.text);
    if (amount == null) return;

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    final error = await widget.onSubmit(
      RecordPaymentInput(
        partyId: widget.party.id,
        invoiceId: _selectedInvoice.id,
        amount: amount,
        note: _noteController.text.trim(),
      ),
    );

    if (!mounted) return;
    if (error != null) {
      setState(() {
        _isSaving = false;
        _errorMessage = error;
      });
      return;
    }

    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return RecordPaymentSheetBody(
      formKey: _formKey,
      partyName: widget.party.name,
      isInvoiceLocked: _isInvoiceLocked,
      openInvoices: widget.openInvoices,
      selectedInvoice: _selectedInvoice,
      amountController: _amountController,
      noteController: _noteController,
      isSaving: _isSaving,
      errorMessage: _errorMessage,
      amountValidator: _validateAmount,
      onClose: () => Navigator.of(context).pop(false),
      onInvoiceChanged: _handleInvoiceChanged,
      onFillFullRemaining: _fillFullRemaining,
      onSave: _handleSave,
    );
  }
}
