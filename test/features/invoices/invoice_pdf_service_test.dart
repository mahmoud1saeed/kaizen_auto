import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kaizen_auto/features/invoices/data/services/invoice_pdf_service.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_entity.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_enums.dart';
import 'package:kaizen_auto/features/settings/domain/entities/shop_settings.dart';

InvoiceDetailsEntity _buildDetails({
  required String number,
  required InvoiceDirection type,
  required InvoicePaymentStatus status,
  required double subtotal,
  double discount = 0,
  double paidAmount = 0,
  int? partyId,
  String? partyName,
  bool isVoided = false,
  DateTime? createdAt,
}) {
  final total = subtotal - discount;
  final effectivePaid = status == InvoicePaymentStatus.paid
      ? total
      : paidAmount;
  return InvoiceDetailsEntity(
    invoice: InvoiceEntity(
      id: 1,
      invoiceNumber: number,
      type: type,
      partyId: partyId,
      partyName: partyName,
      subtotal: subtotal,
      discount: discount,
      total: total,
      paidAmount: effectivePaid,
      remainingAmount: total - effectivePaid,
      paymentStatus: status,
      isVoided: isVoided,
      createdAt: createdAt ?? DateTime(2026, 12, 26, 14, 30),
    ),
    items: const [
      InvoiceItemEntity(
        id: 1,
        invoiceId: 1,
        productId: 10,
        productNameSnapshot: 'زيت محرك 5W-30 التخليقي',
        quantity: 2,
        unitPrice: 450,
        lineTotal: 900,
      ),
      InvoiceItemEntity(
        id: 2,
        invoiceId: 1,
        productId: 11,
        productNameSnapshot: 'فلتر زيت أصلي',
        quantity: 1,
        unitPrice: 100,
        lineTotal: 100,
      ),
    ],
    payments: const [],
  );
}

void _expectValidPdf(Uint8List bytes) {
  expect(bytes, isNotEmpty);
  expect(bytes.length, greaterThan(5));
  expect(ascii.decode(bytes.sublist(0, 5)), '%PDF-');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const fullShop = ShopSettings(
    shopName: 'كايزن أوتو للزيوت وقطع الغيار',
    shopPhone: '01012345678',
    shopAddress: 'القاهرة - مدينة نصر',
  );
  const emptyShop = ShopSettings();

  group('InvoicePdfService', () {
    late InvoicePdfService service;

    setUpAll(() => service = InvoicePdfService());

    test('generates PDF for paid sale with party and shop settings', () async {
      final bytes = await service.generateInvoicePdf(
        details: _buildDetails(
          number: 'SAL-2026-0001',
          type: InvoiceDirection.sale,
          status: InvoicePaymentStatus.paid,
          subtotal: 1000,
          partyId: 5,
          partyName: 'أحمد محمود',
        ),
        shopSettings: fullShop,
      );
      _expectValidPdf(bytes);
    });

    test(
      'generates PDF for partial sale with discount, no party/shop',
      () async {
        final bytes = await service.generateInvoicePdf(
          details: _buildDetails(
            number: 'SAL-2026-0002',
            type: InvoiceDirection.sale,
            status: InvoicePaymentStatus.partial,
            subtotal: 1000,
            discount: 150,
            paidAmount: 300,
          ),
          shopSettings: emptyShop,
        );
        _expectValidPdf(bytes);
      },
    );

    test('generates PDF for credit purchase with party and shop', () async {
      final bytes = await service.generateInvoicePdf(
        details: _buildDetails(
          number: 'PUR-2026-0001',
          type: InvoiceDirection.purchase,
          status: InvoicePaymentStatus.credit,
          subtotal: 1000,
          partyId: 9,
          partyName: 'شركة النور للاستيراد',
        ),
        shopSettings: fullShop,
      );
      _expectValidPdf(bytes);
    });

    test(
      'generates PDF for voided invoice with and without party/shop',
      () async {
        final withDetails = await service.generateInvoicePdf(
          details: _buildDetails(
            number: 'SAL-2026-0003',
            type: InvoiceDirection.sale,
            status: InvoicePaymentStatus.partial,
            subtotal: 1000,
            paidAmount: 200,
            partyId: 5,
            partyName: 'أحمد محمود',
            isVoided: true,
          ),
          shopSettings: fullShop,
        );
        final minimal = await service.generateInvoicePdf(
          details: _buildDetails(
            number: 'PUR-2026-0002',
            type: InvoiceDirection.purchase,
            status: InvoicePaymentStatus.credit,
            subtotal: 1000,
            isVoided: true,
          ),
          shopSettings: emptyShop,
        );
        _expectValidPdf(withDetails);
        _expectValidPdf(minimal);
      },
    );
  });

  group('InvoicePdfService.buildPdfFileName', () {
    test('formats party name, zero-padded date, and invoice number', () {
      final invoice = _buildDetails(
        number: 'SAL-2026-0001',
        type: InvoiceDirection.sale,
        status: InvoicePaymentStatus.paid,
        subtotal: 500,
        partyName: 'أحمد محمود',
        createdAt: DateTime(2026, 1, 5),
      ).invoice;
      expect(
        InvoicePdfService.buildPdfFileName(invoice),
        'أحمد_محمود_2026-01-05_#SAL-2026-0001.pdf',
      );
    });

    test('uses Arabic cash fallback when partyName is null or blank', () {
      final sale = _buildDetails(
        number: 'SAL-2',
        type: InvoiceDirection.sale,
        status: InvoicePaymentStatus.paid,
        subtotal: 100,
      ).invoice;
      final purchase = _buildDetails(
        number: 'PUR-2',
        type: InvoiceDirection.purchase,
        status: InvoicePaymentStatus.paid,
        subtotal: 100,
        partyName: '   ',
      ).invoice;
      expect(
        InvoicePdfService.buildPdfFileName(sale),
        'عميل_نقدي_2026-12-26_#SAL-2.pdf',
      );
      expect(
        InvoicePdfService.buildPdfFileName(purchase),
        'مورد_نقدي_2026-12-26_#PUR-2.pdf',
      );
    });

    test('strips illegal filename chars and avoids duplicate # prefix', () {
      final invoice = _buildDetails(
        number: '#PUR/2026:0003',
        type: InvoiceDirection.purchase,
        status: InvoicePaymentStatus.credit,
        subtotal: 1000,
        partyName: r'شركة النور / فرع: "1" *test? <A> | B\C',
      ).invoice;
      expect(
        InvoicePdfService.buildPdfFileName(invoice),
        'شركة_النور_فرع_1_test_A_BC_2026-12-26_#PUR20260003.pdf',
      );
    });

    test('falls back when partyName has only illegal characters', () {
      final sale = _buildDetails(
        number: 'SAL-9',
        type: InvoiceDirection.sale,
        status: InvoicePaymentStatus.paid,
        subtotal: 50,
        partyName: r'/\:*?"<>|',
      ).invoice;
      final purchase = _buildDetails(
        number: 'PUR-9',
        type: InvoiceDirection.purchase,
        status: InvoicePaymentStatus.paid,
        subtotal: 50,
        partyName: '///',
      ).invoice;
      expect(
        InvoicePdfService.buildPdfFileName(sale),
        'عميل_نقدي_2026-12-26_#SAL-9.pdf',
      );
      expect(
        InvoicePdfService.buildPdfFileName(purchase),
        'مورد_نقدي_2026-12-26_#PUR-9.pdf',
      );
    });
  });
}
