import 'package:flutter/material.dart';
import '../models/product.dart';
import '../models/sale.dart';
import '../services/database_helper.dart';

class InventoryProvider extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  List<Product> _products = [];
  List<Sale> _sales = [];
  bool _isLoading = false;

  List<Product> get products => _products;
  List<Sale> get sales => _sales;
  bool get isLoading => _isLoading;

  // --- Indicadores del Dashboard (CU-08) ---
  int get totalProducts => _products.length;
  
  int get outOfStockProducts => _products.where((p) => p.stock == 0).length;
  
  // RN-19: Un producto tendrá stock bajo cuando tenga 3 unidades o menos.
  // RN-20: Un producto agotado tendrá stock igual a 0.
  // Por ende, stock bajo excluye los agotados para no duplicar indicadores.
  int get lowStockProducts => _products.where((p) => p.stock > 0 && p.stock <= 3).length;
  
  int get totalSalesCount => _sales.length;

  double get totalSalesAmount {
    double total = 0;
    for (var sale in _sales) {
      total += sale.salePrice * sale.quantity;
    }
    return total;
  }

  /// Cargar el inventario completo y el historial de ventas
  Future<void> loadInventory() async {
    _isLoading = true;
    notifyListeners();

    try {
      _products = await _dbHelper.getProducts();
      _sales = await _dbHelper.getSales();
    } catch (e) {
      debugPrint("Error al cargar inventario: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Buscar productos en tiempo real (CU-03)
  Future<void> search(String query) async {
    if (query.trim().isEmpty) {
      await loadInventory();
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      _products = await _dbHelper.searchProducts(query.trim());
    } catch (e) {
      debugPrint("Error al buscar productos: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Agregar Producto (CU-01)
  /// Retorna un mensaje de error si falla, o `null` si fue exitoso
  Future<String?> addProduct(Product product) async {
    // RN-01: El nombre del producto es obligatorio
    if (product.name.trim().isEmpty) {
      return "El nombre del producto es obligatorio.";
    }

    // Marca es obligatoria
    if (product.brand.trim().isEmpty) {
      return "La marca del producto es obligatoria.";
    }

    // RN-02: El precio de compra debe ser mayor a cero
    if (product.purchasePrice <= 0) {
      return "El precio de compra debe ser mayor a cero.";
    }

    // RN-03: El precio de venta debe ser mayor a cero
    if (product.salePrice <= 0) {
      return "El precio de venta debe ser mayor a cero.";
    }

    // RN-04: La existencia inicial no puede ser negativa
    if (product.stock < 0) {
      return "La existencia inicial no puede ser negativa.";
    }

    try {
      // RN-05: No deben existir productos duplicados con el mismo nombre y marca
      bool exists = await _dbHelper.checkProductExists(
        product.name.trim(),
        product.brand.trim(),
      );
      if (exists) {
        return "Ya existe un producto con el mismo nombre y marca.";
      }

      await _dbHelper.insertProduct(product.copyWith(
        name: product.name.trim(),
        brand: product.brand.trim(),
      ));
      
      // RNG-06: El inventario debe actualizarse automáticamente después de cualquier operación.
      await loadInventory();
      return null;
    } catch (e) {
      return "Error al guardar el producto: $e";
    }
  }

  /// Editar Producto (CU-04)
  /// Retorna un mensaje de error si falla, o `null` si fue exitoso
  Future<String?> updateProduct(Product product) async {
    if (product.id == null) return "ID de producto inválido.";

    // RN-12: El nombre del producto no puede quedar vacío
    if (product.name.trim().isEmpty) {
      return "El nombre del producto no puede quedar vacío.";
    }

    if (product.brand.trim().isEmpty) {
      return "La marca del producto no puede quedar vacía.";
    }

    // RN-11: El precio de venta debe ser mayor que cero
    if (product.salePrice <= 0) {
      return "El precio de venta debe ser mayor que cero.";
    }

    if (product.purchasePrice <= 0) {
      return "El precio de compra debe ser mayor que cero.";
    }

    // RN-10: El stock nunca podrá ser negativo
    if (product.stock < 0) {
      return "El stock no puede ser negativo.";
    }

    try {
      // RN-05 (Aplicado a edición): Evitar duplicar nombre + marca con otro producto existente
      bool exists = await _dbHelper.checkProductExists(
        product.name.trim(),
        product.brand.trim(),
        excludeId: product.id,
      );
      if (exists) {
        return "Ya existe otro producto con el mismo nombre y marca.";
      }

      await _dbHelper.updateProduct(product.copyWith(
        name: product.name.trim(),
        brand: product.brand.trim(),
      ));

      await loadInventory();
      return null;
    } catch (e) {
      return "Error al actualizar el producto: $e";
    }
  }

  /// Eliminar Producto (CU-05)
  Future<void> deleteProduct(int id) async {
    try {
      await _dbHelper.deleteProduct(id);
      await loadInventory();
    } catch (e) {
      debugPrint("Error al eliminar producto: $e");
    }
  }

  /// Registrar Venta (CU-06)
  /// Retorna un mensaje de error si falla, o `null` si fue exitoso
  Future<String?> registerSale(int productId, int quantity) async {
    // RN-15 & RN-16: No se pueden registrar ventas con cantidad igual a cero o negativas.
    if (quantity <= 0) {
      return "La cantidad a vender debe ser mayor a cero.";
    }

    try {
      Product? product = await _dbHelper.getProductById(productId);
      if (product == null) {
        return "El producto seleccionado no existe.";
      }

      // RN-17: El sistema no permitirá vender más unidades de las disponibles
      if (quantity > product.stock) {
        return "Stock insuficiente. Unidades disponibles: ${product.stock}";
      }

      final sale = Sale(
        productId: productId,
        productName: product.name,
        productBrand: product.brand,
        quantity: quantity,
        salePrice: product.salePrice,
        saleDate: DateTime.now(),
      );

      // RNG-05: Todas las ventas deben afectar inmediatamente el inventario.
      await _dbHelper.registerSaleTransaction(sale);
      await loadInventory();
      return null;
    } catch (e) {
      return "Error al registrar la venta: $e";
    }
  }
}
