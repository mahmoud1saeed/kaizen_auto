import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kaizen_auto/core/routing/app_routes.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_entity.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_enums.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_failure.dart';
import 'package:kaizen_auto/features/invoices/presentation/controllers/create_invoice/create_invoice_cubit.dart';
import 'package:kaizen_auto/features/invoices/presentation/controllers/create_invoice/create_invoice_state.dart';
import 'package:kaizen_auto/features/invoices/presentation/widgets/create_invoice_form_body.dart';
import 'package:kaizen_auto/features/invoices/presentation/widgets/invoices_empty_state.dart';
import 'package:kaizen_auto/features/invoices/presentation/widgets/product_picker_sheet.dart';
import 'package:kaizen_auto/features/invoices/presentation/widgets/quick_party_sheet.dart';
import 'package:kaizen_auto/features/invoices/presentation/widgets/quick_product_sheet.dart';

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
      onQuickAdd: state.type == InvoiceDirection.purchase
          ? (initialName) => _openQuickProductSheet(initialName: initialName)
          : null,
    );
    if (selected == null || !mounted) return;
    context.read<CreateInvoiceCubit>().addProduct(selected);
  }

  Future<InvoiceProductOption?> _openQuickProductSheet({
    String? initialName,
  }) async {
    final cubit = context.read<CreateInvoiceCubit>();
    final created = await QuickProductSheet.show(
      context,
      categories: cubit.state.categories,
      initialName: initialName,
      onCreate:
          ({
            required categoryId,
            required name,
            purchasePrice,
            sellPrice,
            minStock,
          }) => cubit.createQuickProduct(
            categoryId: categoryId,
            name: name,
            purchasePrice: purchasePrice,
            sellPrice: sellPrice,
            minStock: minStock,
          ),
    );
    if (created != null && mounted) {
      _showSnack('تمت إضافة الصنف "${created.name}" للفاتورة');
    }
    return created;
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
          return CreateInvoiceFormBody(
            state: state,
            cubit: context.read<CreateInvoiceCubit>(),
            discountController: _discountController,
            paidAmountController: _paidAmountController,
            onAddParty: () => _openQuickPartySheet(state),
            onAddProduct: () => _openProductPicker(state),
            onSave: _handleSave,
          );
        },
      ),
    );
  }
}
