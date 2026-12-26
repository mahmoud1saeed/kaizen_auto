import 'package:flutter/material.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_entity.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_enums.dart';

/// Confirmation dialog shown before voiding/cancelling an invoice.
class VoidInvoiceDialog extends StatelessWidget {
  const VoidInvoiceDialog({super.key, required this.invoice});

  final InvoiceEntity invoice;

  static Future<bool?> show(BuildContext context, InvoiceEntity invoice) {
    return showDialog<bool>(
      context: context,
      builder: (_) => VoidInvoiceDialog(invoice: invoice),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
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
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('تراجع'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.crimson,
            foregroundColor: AppColors.crispWhite,
          ),
          child: const Text('تأكيد الإلغاء'),
        ),
      ],
    );
  }
}
