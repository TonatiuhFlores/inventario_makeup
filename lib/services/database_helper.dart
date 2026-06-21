import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../models/product.dart';
import '../models/sale.dart';

class DatabaseHelper {
  static const _databaseName = "inventario_makeup.db";
  static const _databaseVersion = 1;

  // Singleton class
  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, _databaseName);
    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Tabla de Productos
    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        brand TEXT NOT NULL,
        purchase_price REAL NOT NULL,
        sale_price REAL NOT NULL,
        stock INTEGER NOT NULL,
        UNIQUE(name, brand)
      )
    ''');

    // Tabla de Ventas
    await db.execute('''
      CREATE TABLE sales (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        product_id INTEGER NOT NULL,
        product_name TEXT NOT NULL,
        product_brand TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        sale_price REAL NOT NULL,
        sale_date TEXT NOT NULL
      )
    ''');

    // Cargar algunos maquillajes de ejemplo
    await _insertDemoData(db);
  }

  Future<void> _insertDemoData(Database db) async {
    final demoProducts = [
      Product(name: 'Labial Mate Velvet', brand: 'Maybelline', purchasePrice: 5.50, salePrice: 10.90, stock: 12),
      Product(name: 'Base de Maquillaje Fit Me', brand: 'Maybelline', purchasePrice: 8.00, salePrice: 15.50, stock: 3), // Bajo Stock
      Product(name: 'Corrector Instant Age Rewind', brand: 'Maybelline', purchasePrice: 6.20, salePrice: 12.00, stock: 8),
      Product(name: 'Máscara Lash Sensational', brand: 'Maybelline', purchasePrice: 7.00, salePrice: 14.00, stock: 0), // Agotado
      Product(name: 'Paleta de Sombras Nude', brand: 'L\'Oreal', purchasePrice: 12.50, salePrice: 24.99, stock: 5),
      Product(name: 'Rubor Powder Blush', brand: 'MAC', purchasePrice: 18.00, salePrice: 35.00, stock: 2), // Bajo Stock
    ];

    for (var product in demoProducts) {
      await db.insert('products', product.toMap());
    }
    
    // Insertar un par de ventas de ejemplo también para poblar el Dashboard
    final demoSales = [
      Sale(
        productId: 1,
        productName: 'Labial Mate Velvet',
        productBrand: 'Maybelline',
        quantity: 2,
        salePrice: 10.90,
        saleDate: DateTime.now().subtract(const Duration(days: 2)),
      ),
      Sale(
        productId: 3,
        productName: 'Corrector Instant Age Rewind',
        productBrand: 'Maybelline',
        quantity: 1,
        salePrice: 12.00,
        saleDate: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ];

    for (var sale in demoSales) {
      await db.insert('sales', sale.toMap());
    }
  }

  // --- CRUD PRODUCTOS ---

  Future<List<Product>> getProducts() async {
    Database db = await instance.database;
    // RNG-06: Los productos deben mostrarse ordenados alfabéticamente
    final List<Map<String, dynamic>> maps = await db.query('products', orderBy: 'name COLLATE NOCASE ASC');
    return List.generate(maps.length, (i) => Product.fromMap(maps[i]));
  }

  Future<Product?> getProductById(int id) async {
    Database db = await instance.database;
    final List<Map<String, dynamic>> maps = await db.query('products', where: 'id = ?', whereArgs: [id]);
    if (maps.isNotEmpty) {
      return Product.fromMap(maps.first);
    }
    return null;
  }

  Future<int> insertProduct(Product product) async {
    Database db = await instance.database;
    // Las validaciones de negocio se harán en la UI/Provider,
    // pero aquí la base de datos disparará una excepción si hay duplicado debido al UNIQUE(name, brand).
    return await db.insert('products', product.toMap());
  }

  Future<int> updateProduct(Product product) async {
    Database db = await instance.database;
    return await db.update(
      'products',
      product.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  Future<int> deleteProduct(int id) async {
    Database db = await instance.database;
    return await db.delete(
      'products',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // --- BUSCAR PRODUCTO ---

  Future<List<Product>> searchProducts(String query) async {
    Database db = await instance.database;
    // RN-08: La búsqueda debe permitir coincidencias parciales.
    // RN-09: La búsqueda no distinguirá entre mayúsculas y minúsculas (LIKE de SQLite no distingue por defecto para ASCII).
    // Buscaremos por nombre o por marca
    final List<Map<String, dynamic>> maps = await db.query(
      'products',
      where: 'name LIKE ? OR brand LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
      orderBy: 'name COLLATE NOCASE ASC',
    );
    return List.generate(maps.length, (i) => Product.fromMap(maps[i]));
  }

  // Check unique constraint
  Future<bool> checkProductExists(String name, String brand, {int? excludeId}) async {
    Database db = await instance.database;
    List<Map<String, dynamic>> maps;
    if (excludeId != null) {
      maps = await db.query(
        'products',
        where: 'name = ? AND brand = ? AND id != ?',
        whereArgs: [name, brand, excludeId],
      );
    } else {
      maps = await db.query(
        'products',
        where: 'name = ? AND brand = ?',
        whereArgs: [name, brand],
      );
    }
    return maps.isNotEmpty;
  }

  // --- CRUD VENTAS ---

  Future<List<Sale>> getSales() async {
    Database db = await instance.database;
    final List<Map<String, dynamic>> maps = await db.query('sales', orderBy: 'sale_date DESC');
    return List.generate(maps.length, (i) => Sale.fromMap(maps[i]));
  }

  /// Registrar venta con transacción SQLite para descontar stock (RNG-05, RNG-06)
  Future<void> registerSaleTransaction(Sale sale) async {
    Database db = await instance.database;

    await db.transaction((txn) async {
      // 1. Obtener producto y verificar existencia
      final List<Map<String, dynamic>> productMaps = await txn.query(
        'products',
        columns: ['stock'],
        where: 'id = ?',
        whereArgs: [sale.productId],
      );

      if (productMaps.isEmpty) {
        throw Exception("El producto no existe");
      }

      int currentStock = productMaps.first['stock'] as int;

      // RN-17: El sistema no permitirá vender más unidades de las disponibles
      if (sale.quantity > currentStock) {
        throw Exception("Existencias insuficientes. Disponibles: $currentStock");
      }

      // 2. Descontar stock
      int newStock = currentStock - sale.quantity;
      await txn.update(
        'products',
        {'stock': newStock},
        where: 'id = ?',
        whereArgs: [sale.productId],
      );

      // 3. Insertar venta
      await txn.insert('sales', sale.toMap());
    });
  }
}
