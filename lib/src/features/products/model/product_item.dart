class ProductItem {
  const ProductItem({
    required this.id,
    required this.name,
    required this.sku,
    required this.unit,
    required this.stock,
    required this.retailPrice,
    required this.wholesalePrice,
    required this.costPrice,
    required this.discount,
    required this.vat,
    required this.commission,
    required this.taxRate,
    required this.vatGtgt,
    required this.tncn,
    required this.description,
    required this.createdAt,
    required this.updatedAt,
    required this.industry,
    required this.groupIds,
    required this.brandIds,
    required this.applyTax,
    required this.syncBranches,
    required this.initInventory,
    required this.combo,
  });

  final String id;
  final String name;
  final String sku;
  final String unit;
  final int stock;
  final int retailPrice;
  final int wholesalePrice;
  final int costPrice;
  final double discount;
  final double vat;
  final double commission;
  final double taxRate;
  final double vatGtgt;
  final double tncn;
  final String description;
  final String createdAt;
  final String updatedAt;
  final String? industry;
  final List<String> groupIds;
  final List<String> brandIds;
  final bool applyTax;
  final bool syncBranches;
  final bool initInventory;
  final bool combo;
}
