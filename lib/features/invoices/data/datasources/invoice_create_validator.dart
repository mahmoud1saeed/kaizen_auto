import 'package:drift/drift.dart';
import 'package:kaizen_auto/core/database/app_database.dart';
import 'package:kaizen_auto/features/invoices/data/datasources/invoice_read_models.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_entity.dart';

/// Validated invoice creation payload ready to be persisted inside a transaction.
class ValidatedInvoiceDraft {
  const ValidatedInvoiceDraft({
    required this.party,
    required this.requestedQtyByProduct,
    required this.productsById,
    required this.subtotal,
    required this.total,
    required this.normalizedPaid,
    required this.remaining,
  });

  final Party? party;
  final Map<int, double> requestedQtyByProduct;
  final Map<int, Product> productsById;
  final double subtotal;
  final double total;
  final double normalizedPaid;
  final double remaining;
}

/// Validates party, stock availability, and totals before creating an invoice.
Future<ValidatedInvoiceDraft> validateAndPrepareInvoiceCreate({
  required PartiesDao partiesDao,
  required ProductsDao productsDao,
  required InvoiceType type,
  required int? partyId,
  required List<CreateInvoiceLineInput> items,
  required double discount,
  required PaymentStatus paymentStatus,
  required double paidAmount,
}) async {
  if (items.isEmpty) {
    throw const InvoicesDataException(
      'أضف صنفاً واحداً على الأقل قبل حفظ الفاتورة',
    );
  }

  Party? party;
  if (partyId != null) {
    party = await partiesDao.getById(partyId);
    if (party == null) {
      throw const InvoicesDataException('العميل أو المورد غير موجود');
    }
  }

  if (paymentStatus != PaymentStatus.paid && party == null) {
    final partyLabel = type == InvoiceType.sale ? 'العميل' : 'المورد';
    throw InvoicesDataException(
      'اختيار $partyLabel إجباري في حالة الدفع الجزئي أو الآجل',
    );
  }

  // Aggregate requested quantity per product to guarantee no negative stock
  // even if a product appears more than once in the payload.
  final requestedQtyByProduct = <int, double>{};
  final productsById = <int, Product>{};
  for (final item in items) {
    if (item.quantity <= 0) {
      throw const InvoicesDataException('يجب أن تكون كمية كل صنف أكبر من صفر');
    }
    if (item.unitPrice < 0) {
      throw const InvoicesDataException(
        'لا يمكن أن يكون سعر الوحدة قيمة سالبة',
      );
    }
    final product =
        productsById[item.productId] ??
        await productsDao.getById(item.productId);
    if (product == null || product.isArchived) {
      throw const InvoicesDataException('أحد الأصناف غير موجود أو مؤرشف');
    }
    productsById[item.productId] = product;
    requestedQtyByProduct[item.productId] =
        (requestedQtyByProduct[item.productId] ?? 0) + item.quantity;
  }

  if (type == InvoiceType.sale) {
    for (final entry in requestedQtyByProduct.entries) {
      final product = productsById[entry.key]!;
      final requested = entry.value;
      if (requested > product.quantity) {
        throw InvoicesDataException(
          'الكمية المتاحة من "${product.name}" غير كافية '
          '(المتاح: ${formatInvoiceQty(product.quantity)}، المطلوب: ${formatInvoiceQty(requested)})',
        );
      }
    }
  }

  double subtotal = 0;
  for (final item in items) {
    subtotal += item.quantity * item.unitPrice;
  }

  if (discount < 0 || discount > subtotal) {
    throw const InvoicesDataException(
      'قيمة الخصم لا يمكن أن تتجاوز المجموع الفرعي',
    );
  }

  final total = subtotal - discount;
  if (total <= 0) {
    throw const InvoicesDataException(
      'الإجمالي النهائي للفاتورة يجب أن يكون أكبر من صفر',
    );
  }

  final double normalizedPaid;
  switch (paymentStatus) {
    case PaymentStatus.paid:
      normalizedPaid = total;
    case PaymentStatus.credit:
      normalizedPaid = 0;
    case PaymentStatus.partial:
      if (paidAmount <= 0 || paidAmount >= total) {
        throw const InvoicesDataException(
          'المبلغ المدفوع في الدفع الجزئي يجب أن يكون أكبر من صفر وأقل من الإجمالي النهائي',
        );
      }
      normalizedPaid = paidAmount;
  }

  return ValidatedInvoiceDraft(
    party: party,
    requestedQtyByProduct: requestedQtyByProduct,
    productsById: productsById,
    subtotal: subtotal,
    total: total,
    normalizedPaid: normalizedPaid,
    remaining: total - normalizedPaid,
  );
}

/// Generates the next sequential invoice number with `INV-` or `PUR-` prefix.
Future<String> generateNextInvoiceNumber(
  AppDatabase database,
  InvoiceType type,
) async {
  final latest =
      await (database.select(database.invoices)
            ..orderBy([(i) => OrderingTerm.desc(i.id)])
            ..limit(1))
          .getSingleOrNull();
  final nextSeq = (latest?.id ?? 0) + 1;
  final prefix = type == InvoiceType.sale ? 'INV' : 'PUR';
  return '$prefix-${nextSeq.toString().padLeft(4, '0')}';
}

/// Formats stock quantity values concisely for Arabic validation messages.
String formatInvoiceQty(double value) {
  if (value == value.roundToDouble()) return value.toInt().toString();
  return value
      .toStringAsFixed(2)
      .replaceFirst(RegExp(r'0+$'), '')
      .replaceFirst(RegExp(r'\.$'), '');
}
