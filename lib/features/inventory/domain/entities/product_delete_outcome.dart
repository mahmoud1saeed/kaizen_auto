/// Outcome returned when removing a product from inventory.
enum ProductDeleteOutcome {
  /// Soft-deleted (`isArchived = true`) because the product is referenced in
  /// at least one invoice line item.
  archived,

  /// Permanently removed from the database because no invoice references it.
  deleted,
}
