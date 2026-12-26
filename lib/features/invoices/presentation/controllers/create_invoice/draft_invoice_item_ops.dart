import 'package:kaizen_auto/features/invoices/domain/entities/invoice_entity.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_enums.dart';
import 'package:kaizen_auto/features/invoices/presentation/controllers/create_invoice/create_invoice_state.dart';

/// Pure list-mutation helpers for [DraftInvoiceItem] collections.
abstract final class DraftInvoiceItemOps {
  static List<DraftInvoiceItem> syncWithProducts(
    List<DraftInvoiceItem> items,
    List<InvoiceProductOption> products,
  ) {
    final byId = {for (final p in products) p.id: p};
    return items
        .map((item) {
          final latest = byId[item.productId];
          if (latest == null) return item;
          return item.copyWith(
            productName: latest.name,
            availableStock: latest.quantity,
            defaultSellPrice: latest.sellPrice,
            defaultPurchasePrice: latest.purchasePrice,
          );
        })
        .toList(growable: false);
  }

  static List<DraftInvoiceItem> applyDirectionPrices(
    List<DraftInvoiceItem> items,
    InvoiceDirection nextType,
  ) => items
      .map((item) {
        final nextDefault = nextType == InvoiceDirection.sale
            ? item.defaultSellPrice
            : item.defaultPurchasePrice;
        return item.copyWith(unitPrice: nextDefault ?? item.unitPrice);
      })
      .toList(growable: false);

  static List<DraftInvoiceItem> addOrIncrement(
    List<DraftInvoiceItem> items,
    InvoiceProductOption product,
    InvoiceDirection type,
  ) {
    final existingIdx = items.indexWhere((i) => i.productId == product.id);
    if (existingIdx != -1) {
      final updated = [...items];
      final existing = updated[existingIdx];
      updated[existingIdx] = existing.copyWith(quantity: existing.quantity + 1);
      return updated;
    }
    return [
      ...items,
      DraftInvoiceItem(
        productId: product.id,
        productName: product.name,
        availableStock: product.quantity,
        quantity: 1,
        unitPrice: product.defaultUnitPriceFor(type) ?? 0,
        defaultSellPrice: product.sellPrice,
        defaultPurchasePrice: product.purchasePrice,
      ),
    ];
  }

  static List<DraftInvoiceItem> stepQuantity(
    List<DraftInvoiceItem> items,
    int productId,
    double delta,
  ) => items
      .map((item) {
        if (item.productId != productId) return item;
        final nextQty = (item.quantity + delta).clamp(1.0, 999999.0);
        return item.copyWith(quantity: nextQty);
      })
      .toList(growable: false);

  static List<DraftInvoiceItem> updateUnitPrice(
    List<DraftInvoiceItem> items,
    int productId,
    double price,
  ) {
    final sanitized = price < 0 ? 0.0 : price;
    return items
        .map(
          (item) => item.productId == productId
              ? item.copyWith(unitPrice: sanitized)
              : item,
        )
        .toList(growable: false);
  }
}
