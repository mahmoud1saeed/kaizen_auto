/// Centralized route paths and names for `go_router`.
abstract final class AppRoutes {
  static const String homePath = '/home';
  static const String homeName = 'home';

  static const String inventoryPath = '/inventory';
  static const String inventoryName = 'inventory';

  static const String inventoryCategoriesPath = '/inventory/categories';
  static const String inventoryCategoriesName = 'inventoryCategories';

  static const String invoicesPath = '/invoices';
  static const String invoicesName = 'invoices';

  static const String invoiceCreatePath = '/invoices/new';
  static const String invoiceCreateName = 'invoiceCreate';

  static const String invoiceDetailsPath = '/invoices/:id';
  static const String invoiceDetailsName = 'invoiceDetails';

  static const String accountsPath = '/accounts';
  static const String accountsName = 'accounts';

  static const String partyDetailsPath = '/accounts/:id';
  static const String partyDetailsName = 'partyDetails';

  static const String settingsPath = '/settings';
  static const String settingsName = 'settings';

  static const String lockPath = '/lock';
  static const String lockName = 'lock';
}
