import 'package:kaizen_auto/features/invoices/data/services/invoice_pdf_palette.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_entity.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_enums.dart';
import 'package:kaizen_auto/features/invoices/presentation/utils/invoice_formatters.dart';
import 'package:kaizen_auto/features/settings/domain/entities/shop_settings.dart';
import 'package:pdf/widgets.dart' as pw;

/// PDF header and party summary box builders.
abstract final class InvoicePdfHeader {
  static pw.Widget buildHeader({
    required ShopSettings shop,
    required InvoiceEntity invoice,
  }) {
    final (badgeBg, badgeFg, statusLabel) = InvoicePdfPalette.statusStyle(
      invoice,
    );
    return pw.Container(
      padding: const pw.EdgeInsets.all(14),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: InvoicePdfPalette.border),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  shop.displayShopName,
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                    color: InvoicePdfPalette.navy,
                  ),
                ),
                if (shop.shopPhone.trim().isNotEmpty)
                  pw.Text(
                    'هاتف: ${shop.shopPhone.trim()}',
                    style: pw.TextStyle(
                      fontSize: 10,
                      color: InvoicePdfPalette.subtext,
                    ),
                  ),
                if (shop.shopAddress.trim().isNotEmpty)
                  pw.Text(
                    shop.shopAddress.trim(),
                    style: pw.TextStyle(
                      fontSize: 10,
                      color: InvoicePdfPalette.subtext,
                    ),
                  ),
              ],
            ),
          ),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Text(
                invoice.type.fullArabicLabel,
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                  color: InvoicePdfPalette.navy,
                ),
              ),
              pw.SizedBox(height: 2),
              pw.Text(
                invoice.invoiceNumber,
                textDirection: pw.TextDirection.ltr,
                style: pw.TextStyle(
                  fontSize: 11,
                  color: InvoicePdfPalette.subtext,
                ),
              ),
              pw.SizedBox(height: 2),
              pw.Text(
                InvoiceFormatters.formatDateTime(invoice.createdAt),
                textDirection: pw.TextDirection.ltr,
                style: pw.TextStyle(
                  fontSize: 9,
                  color: InvoicePdfPalette.subtext,
                ),
              ),
              pw.SizedBox(height: 6),
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 3,
                ),
                decoration: pw.BoxDecoration(
                  color: badgeBg,
                  borderRadius: pw.BorderRadius.circular(12),
                ),
                child: pw.Text(
                  statusLabel,
                  style: pw.TextStyle(
                    fontSize: 9,
                    fontWeight: pw.FontWeight.bold,
                    color: badgeFg,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget buildPartyBox(InvoiceEntity invoice) {
    final partyLabel = invoice.type == InvoiceDirection.sale
        ? 'العميل'
        : 'المورد';
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: pw.BoxDecoration(
        color: InvoicePdfPalette.muted,
        borderRadius: pw.BorderRadius.circular(6),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            '$partyLabel: ${invoice.displayPartyName}',
            style: pw.TextStyle(
              fontSize: 11,
              fontWeight: pw.FontWeight.bold,
              color: InvoicePdfPalette.navy,
            ),
          ),
          if (invoice.isVoided)
            pw.Text(
              'ملغاة',
              style: pw.TextStyle(
                fontSize: 10,
                fontWeight: pw.FontWeight.bold,
                color: InvoicePdfPalette.crimsonFg,
              ),
            ),
        ],
      ),
    );
  }
}
