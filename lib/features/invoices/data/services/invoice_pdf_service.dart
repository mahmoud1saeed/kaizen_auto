import 'dart:io';

import 'package:flutter/services.dart';
import 'package:kaizen_auto/features/invoices/data/services/invoice_pdf_header.dart';
import 'package:kaizen_auto/features/invoices/data/services/invoice_pdf_widgets.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_entity.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_enums.dart';
import 'package:kaizen_auto/features/settings/domain/entities/shop_settings.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

/// Generates and shares 100% offline Arabic RTL invoice PDFs using bundled
/// Cairo TTF fonts (`assets/fonts/Cairo-Regular.ttf` & `Cairo-Bold.ttf`).
class InvoicePdfService {
  pw.Font? _regularFont;
  pw.Font? _boldFont;

  /// Builds a sanitized PDF filename:
  /// `<partyName>_<yyyy-MM-dd>_#<invoiceNumber>.pdf`.
  static String buildPdfFileName(InvoiceEntity invoice) {
    final fallbackParty = invoice.type == InvoiceDirection.sale
        ? 'عميل_نقدي'
        : 'مورد_نقدي';
    final sanitizedParty = _sanitizeFileNamePart(invoice.partyName ?? '');
    final safeParty = sanitizedParty.isEmpty ? fallbackParty : sanitizedParty;

    final d = invoice.createdAt;
    final datePart =
        '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';

    final rawNumber = invoice.invoiceNumber.trim();
    final cleanNumber = rawNumber.startsWith('#')
        ? rawNumber.substring(1)
        : rawNumber;
    final sanitizedNumber = _sanitizeFileNamePart(cleanNumber);
    final safeNumber = sanitizedNumber.isEmpty ? 'invoice' : sanitizedNumber;

    return '${safeParty}_${datePart}_#$safeNumber.pdf';
  }

  static String _sanitizeFileNamePart(String input) => input
      .trim()
      .replaceAll(RegExp(r'[/\\:*?"<>|]'), '')
      .replaceAll(RegExp(r'\s+'), '_')
      .replaceAll(RegExp(r'_+'), '_')
      .replaceAll(RegExp(r'^_+|_+$'), '');

  Future<(pw.Font, pw.Font)> _loadFonts() async {
    final regular =
        _regularFont ??
        pw.Font.ttf(await rootBundle.load('assets/fonts/Cairo-Regular.ttf'));
    final bold =
        _boldFont ??
        pw.Font.ttf(await rootBundle.load('assets/fonts/Cairo-Bold.ttf'));
    _regularFont = regular;
    _boldFont = bold;
    return (regular, bold);
  }

  Future<Uint8List> generateInvoicePdf({
    required InvoiceDetailsEntity details,
    required ShopSettings shopSettings,
  }) async {
    final (regularFont, boldFont) = await _loadFonts();
    final invoice = details.invoice;
    final doc = pw.Document(
      title: invoice.invoiceNumber,
      author: shopSettings.displayShopName,
    );

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        textDirection: pw.TextDirection.rtl,
        theme: pw.ThemeData.withFont(base: regularFont, bold: boldFont),
        build: (context) => [
          InvoicePdfHeader.buildHeader(shop: shopSettings, invoice: invoice),
          pw.SizedBox(height: 14),
          InvoicePdfHeader.buildPartyBox(invoice),
          pw.SizedBox(height: 16),
          InvoicePdfWidgets.buildItemsTable(details.items),
          pw.SizedBox(height: 16),
          pw.Align(
            alignment: pw.Alignment.centerLeft,
            child: InvoicePdfWidgets.buildTotals(invoice),
          ),
        ],
        footer: (context) => pw.Container(
          alignment: pw.Alignment.center,
          padding: const pw.EdgeInsets.only(top: 10),
          decoration: pw.BoxDecoration(
            border: pw.Border(
              top: pw.BorderSide(color: PdfColor.fromHex('E2E8F0'), width: 0.7),
            ),
          ),
          child: pw.Text(
            '${shopSettings.displayShopName} — Kaizen Auto Offline Invoice',
            textDirection: pw.TextDirection.ltr,
            style: pw.TextStyle(fontSize: 8, color: PdfColor.fromHex('64748B')),
          ),
        ),
      ),
    );

    return doc.save();
  }

  Future<void> shareInvoicePdf({
    required InvoiceDetailsEntity details,
    required ShopSettings shopSettings,
    Rect? sharePositionOrigin,
  }) async {
    final bytes = await generateInvoicePdf(
      details: details,
      shopSettings: shopSettings,
    );
    final dir = await getTemporaryDirectory();
    final fileName = buildPdfFileName(details.invoice);
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(bytes, flush: true);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/pdf')],
        text:
            '${details.invoice.type.fullArabicLabel} ${details.invoice.invoiceNumber}',
        sharePositionOrigin: sharePositionOrigin,
      ),
    );
  }

  Future<void> printInvoicePdf({
    required InvoiceDetailsEntity details,
    required ShopSettings shopSettings,
  }) async {
    final bytes = await generateInvoicePdf(
      details: details,
      shopSettings: shopSettings,
    );
    await Printing.layoutPdf(
      name: buildPdfFileName(details.invoice),
      onLayout: (_) async => bytes,
    );
  }
}
