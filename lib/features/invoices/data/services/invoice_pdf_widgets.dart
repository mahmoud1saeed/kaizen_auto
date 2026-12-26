import 'package:kaizen_auto/features/invoices/data/services/invoice_pdf_palette.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_entity.dart';
import 'package:kaizen_auto/features/invoices/presentation/utils/invoice_formatters.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// PDF itemized line-items table and totals summary builders.
abstract final class InvoicePdfWidgets {
  static pw.Widget buildItemsTable(List<InvoiceItemEntity> items) {
    return pw.TableHelper.fromTextArray(
      headers: const ['الإجمالي', 'سعر الوحدة', 'الكمية', 'الصنف'],
      data: items
          .map(
            (item) => [
              InvoiceFormatters.formatCurrency(item.lineTotal),
              InvoiceFormatters.formatCurrency(item.unitPrice),
              InvoiceFormatters.formatQuantity(item.quantity),
              item.productNameSnapshot,
            ],
          )
          .toList(growable: false),
      headerStyle: pw.TextStyle(
        color: PdfColors.white,
        fontWeight: pw.FontWeight.bold,
        fontSize: 10,
      ),
      headerDecoration: pw.BoxDecoration(color: InvoicePdfPalette.navy),
      cellStyle: const pw.TextStyle(fontSize: 10),
      cellPadding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      border: pw.TableBorder.all(color: InvoicePdfPalette.border, width: 0.7),
      cellAlignments: {
        0: pw.Alignment.centerLeft,
        1: pw.Alignment.center,
        2: pw.Alignment.center,
        3: pw.Alignment.centerRight,
      },
      headerAlignments: {
        0: pw.Alignment.centerLeft,
        1: pw.Alignment.center,
        2: pw.Alignment.center,
        3: pw.Alignment.centerRight,
      },
    );
  }

  static pw.Widget buildTotals(InvoiceEntity invoice) {
    final (_, badgeFg, statusLabel) = InvoicePdfPalette.statusStyle(invoice);
    return pw.Container(
      width: 240,
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: InvoicePdfPalette.border),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        children: [
          _totalRow(
            'المجموع الفرعي',
            InvoiceFormatters.formatCurrency(invoice.subtotal),
          ),
          _totalRow(
            'الخصم',
            InvoiceFormatters.formatCurrency(invoice.discount),
          ),
          pw.Divider(color: InvoicePdfPalette.border),
          _totalRow(
            'الإجمالي النهائي',
            InvoiceFormatters.formatCurrency(invoice.total),
            bold: true,
          ),
          _totalRow(
            'المدفوع',
            InvoiceFormatters.formatCurrency(invoice.paidAmount),
            color: InvoicePdfPalette.emeraldFg,
          ),
          _totalRow(
            'المتبقي',
            InvoiceFormatters.formatCurrency(invoice.remainingAmount),
            color: invoice.remainingAmount > 0
                ? InvoicePdfPalette.crimsonFg
                : InvoicePdfPalette.subtext,
          ),
          _totalRow('حالة الدفع', statusLabel, color: badgeFg),
        ],
      ),
    );
  }

  static pw.Widget _totalRow(
    String label,
    String value, {
    bool bold = false,
    PdfColor? color,
  }) => pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 2),
    child: pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          label,
          style: pw.TextStyle(
            fontSize: bold ? 11 : 10,
            fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
            color: bold ? InvoicePdfPalette.navy : InvoicePdfPalette.subtext,
          ),
        ),
        pw.Text(
          value,
          style: pw.TextStyle(
            fontSize: bold ? 11 : 10,
            fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
            color: color ?? InvoicePdfPalette.navy,
          ),
        ),
      ],
    ),
  );
}
