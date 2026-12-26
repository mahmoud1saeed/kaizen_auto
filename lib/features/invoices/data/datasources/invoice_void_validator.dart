import 'package:kaizen_auto/core/database/app_database.dart';
import 'package:kaizen_auto/features/invoices/data/datasources/invoice_create_validator.dart';
import 'package:kaizen_auto/features/invoices/data/datasources/invoice_read_models.dart';

/// Computes and validates aggregated stock reversal deltas for voiding an invoice.
Future<Map<int, double>> validateAndPrepareInvoiceVoid({
  required ProductsDao productsDao,
  required Invoice invoice,
  required List<InvoiceItem> items,
}) async {
  // Aggregate reversal per product so purchase void checks exact stock.
  final reverseDeltaByProduct = <int, double>{};
  final productsById = <int, Product>{};
  for (final item in items) {
    final product =
        productsById[item.productId] ??
        await productsDao.getById(item.productId);
    if (product == null) {
      throw const InvoicesDataException('تعذر العثور على أحد أصناف الفاتورة');
    }
    productsById[item.productId] = product;
    final delta = invoice.type == InvoiceType.sale
        ? item.quantity
        : -item.quantity;
    reverseDeltaByProduct[item.productId] =
        (reverseDeltaByProduct[item.productId] ?? 0) + delta;
  }

  if (invoice.type == InvoiceType.purchase) {
    for (final entry in reverseDeltaByProduct.entries) {
      final product = productsById[entry.key]!;
      final delta = entry.value;
      if (product.quantity + delta < 0) {
        throw InvoicesDataException(
          'لا يمكن إلغاء فاتورة الشراء لأن جزءاً من كمية "${product.name}" '
          'غير متاح بالمخزون حالياً (المتاح: ${formatInvoiceQty(product.quantity)}، '
          'المطلوب خصمه: ${formatInvoiceQty(delta.abs())})',
        );
      }
    }
  }

  return reverseDeltaByProduct;
}
