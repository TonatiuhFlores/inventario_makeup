class Product {
  final int? id;
  final String name;
  final String brand;
  final double purchasePrice;
  final double salePrice;
  final int stock;

  Product({
    this.id,
    required this.name,
    required this.brand,
    required this.purchasePrice,
    required this.salePrice,
    required this.stock,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'brand': brand,
      'purchase_price': purchasePrice,
      'sale_price': salePrice,
      'stock': stock,
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] as int?,
      name: map['name'] as String,
      brand: map['brand'] as String,
      purchasePrice: (map['purchase_price'] as num).toDouble(),
      salePrice: (map['sale_price'] as num).toDouble(),
      stock: map['stock'] as int,
    );
  }

  Product copyWith({
    int? id,
    String? name,
    String? brand,
    double? purchasePrice,
    double? salePrice,
    int? stock,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      salePrice: salePrice ?? this.salePrice,
      stock: stock ?? this.stock,
    );
  }
}
