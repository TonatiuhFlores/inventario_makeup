import 'package:flutter_test/flutter_test.dart';
import 'package:inventario_makeup/models/product.dart';
import 'package:inventario_makeup/models/sale.dart';

void main() {
  group('Pruebas unitarias del Modelo de Producto', () {
    test('Creación del Producto y mapeo correcto a Map', () {
      final product = Product(
        id: 1,
        name: 'Labial Mate Velvet',
        brand: 'Maybelline',
        purchasePrice: 5.50,
        salePrice: 10.90,
        stock: 12,
      );

      expect(product.id, 1);
      expect(product.name, 'Labial Mate Velvet');
      expect(product.brand, 'Maybelline');
      expect(product.purchasePrice, 5.50);
      expect(product.salePrice, 10.90);
      expect(product.stock, 12);

      final map = product.toMap();
      expect(map['id'], 1);
      expect(map['name'], 'Labial Mate Velvet');
      expect(map['brand'], 'Maybelline');
      expect(map['purchase_price'], 5.50);
      expect(map['sale_price'], 10.90);
      expect(map['stock'], 12);
    });

    test('Método copyWith actualiza campos correctamente', () {
      final product = Product(
        id: 1,
        name: 'Labial Mate Velvet',
        brand: 'Maybelline',
        purchasePrice: 5.50,
        salePrice: 10.90,
        stock: 12,
      );

      final updated = product.copyWith(stock: 10, salePrice: 11.50);
      expect(updated.id, 1);
      expect(updated.name, 'Labial Mate Velvet');
      expect(updated.stock, 10);
      expect(updated.salePrice, 11.50);
      expect(updated.purchasePrice, 5.50); // Mismo valor original
    });
  });

  group('Pruebas unitarias del Modelo de Venta', () {
    test('Creación de Venta y mapeo de datos', () {
      final date = DateTime.now();
      final sale = Sale(
        id: 5,
        productId: 1,
        productName: 'Labial Mate Velvet',
        productBrand: 'Maybelline',
        quantity: 3,
        salePrice: 10.90,
        saleDate: date,
      );

      expect(sale.id, 5);
      expect(sale.productId, 1);
      expect(sale.productName, 'Labial Mate Velvet');
      expect(sale.productBrand, 'Maybelline');
      expect(sale.quantity, 3);
      expect(sale.salePrice, 10.90);
      expect(sale.saleDate, date);

      final map = sale.toMap();
      expect(map['id'], 5);
      expect(map['product_id'], 1);
      expect(map['product_name'], 'Labial Mate Velvet');
      expect(map['product_brand'], 'Maybelline');
      expect(map['quantity'], 3);
      expect(map['sale_price'], 10.90);
      expect(map['sale_date'], date.toIso8601String());
    });
  });
}
