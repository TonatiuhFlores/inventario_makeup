class Sale {
  final int? id;
  final int productId;
  final String productName;
  final String productBrand;
  final int quantity;
  final double salePrice;
  final DateTime saleDate;

  Sale({
    this.id,
    required this.productId,
    required this.productName,
    required this.productBrand,
    required this.quantity,
    required this.salePrice,
    required this.saleDate,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'product_id': productId,
      'product_name': productName,
      'product_brand': productBrand,
      'quantity': quantity,
      'sale_price': salePrice,
      'sale_date': saleDate.toIso8601String(),
    };
  }

  factory Sale.fromMap(Map<String, dynamic> map) {
    return Sale(
      id: map['id'] as int?,
      productId: map['product_id'] as int,
      productName: map['product_name'] as String,
      productBrand: map['product_brand'] as String,
      quantity: map['quantity'] as int,
      salePrice: (map['sale_price'] as num).toDouble(),
      saleDate: DateTime.parse(map['sale_date'] as String),
    );
  }
}
