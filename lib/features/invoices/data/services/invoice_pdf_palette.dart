import 'package:kaizen_auto/features/invoices/domain/entities/invoice_entity.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_enums.dart';
import 'package:pdf/pdf.dart';

/// Shared PDF palette and payment status badge styling helpers.
abstract final class InvoicePdfPalette {
  static final PdfColor navy = PdfColor.fromHex('0F172A');
  static final PdfColor border = PdfColor.fromHex('E2E8F0');
  static final PdfColor muted = PdfColor.fromHex('F1F5F9');
  static final PdfColor subtext = PdfColor.fromHex('475569');
  static final PdfColor emeraldBg = PdfColor.fromHex('DCFCE7');
  static final PdfColor emeraldFg = PdfColor.fromHex('005320');
  static final PdfColor amberBg = PdfColor.fromHex('FFEDE3');
  static final PdfColor amberFg = PdfColor.fromHex('904D00');
  static final PdfColor crimsonBg = PdfColor.fromHex('FFEDEA');
  static final PdfColor crimsonFg = PdfColor.fromHex('93000B');

  static (PdfColor, PdfColor, String) statusStyle(InvoiceEntity invoice) {
    if (invoice.isVoided) return (crimsonBg, crimsonFg, 'ملغاة');
    return switch (invoice.paymentStatus) {
      InvoicePaymentStatus.paid => (
        emeraldBg,
        emeraldFg,
        invoice.paymentStatus.arabicLabel,
      ),
      InvoicePaymentStatus.partial => (
        amberBg,
        amberFg,
        invoice.paymentStatus.arabicLabel,
      ),
      InvoicePaymentStatus.credit => (
        crimsonBg,
        crimsonFg,
        invoice.paymentStatus.arabicLabel,
      ),
    };
  }
}
