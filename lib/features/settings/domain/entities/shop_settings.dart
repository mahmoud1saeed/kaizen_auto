/// Pure-domain shop profile displayed on exported PDF invoices.
class ShopSettings {
  const ShopSettings({
    this.shopName = '',
    this.shopPhone = '',
    this.shopAddress = '',
  });

  final String shopName;
  final String shopPhone;
  final String shopAddress;

  String get displayShopName {
    final trimmed = shopName.trim();
    return trimmed.isEmpty ? 'Kaizen Auto' : trimmed;
  }

  ShopSettings copyWith({
    String? shopName,
    String? shopPhone,
    String? shopAddress,
  }) => ShopSettings(
    shopName: shopName ?? this.shopName,
    shopPhone: shopPhone ?? this.shopPhone,
    shopAddress: shopAddress ?? this.shopAddress,
  );
}
