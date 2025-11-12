import 'package:pocketbranch/models/product_model.dart';
import 'package:pocketbranch/services/database_service.dart';
import 'package:uuid/uuid.dart';

class ProductService {
  static final ProductService _instance = ProductService._internal();
  factory ProductService() => _instance;
  ProductService._internal();

  final DatabaseService _db = DatabaseService();

  Future<void> initSampleData() async {
    final products = await _db.query('products');
    if (products.isEmpty) {
      final now = DateTime.now();
      final sampleProducts = [
        {
          'id': const Uuid().v4(),
          'name': 'Wireless Mouse',
          'sku': 'WM001',
          'barcode': '123456789001',
          'description': 'Ergonomic wireless mouse with 3 buttons',
          'category': 'Electronics',
          'cost_price': 15.0,
          'selling_price': 25.0,
          'current_stock': 50,
          'min_stock_level': 10,
          'image_url': null,
          'created_at': now.toIso8601String(),
          'updated_at': now.toIso8601String(),
          'last_synced_at': null,
        },
        {
          'id': const Uuid().v4(),
          'name': 'USB-C Cable',
          'sku': 'UC001',
          'barcode': '123456789002',
          'description': 'High-speed USB-C charging cable 6ft',
          'category': 'Electronics',
          'cost_price': 5.0,
          'selling_price': 12.0,
          'current_stock': 100,
          'min_stock_level': 20,
          'image_url': null,
          'created_at': now.toIso8601String(),
          'updated_at': now.toIso8601String(),
          'last_synced_at': null,
        },
        {
          'id': const Uuid().v4(),
          'name': 'Notebook A4',
          'sku': 'NB001',
          'barcode': '123456789003',
          'description': 'Spiral bound notebook, 200 pages',
          'category': 'Stationery',
          'cost_price': 2.0,
          'selling_price': 5.0,
          'current_stock': 75,
          'min_stock_level': 15,
          'image_url': null,
          'created_at': now.toIso8601String(),
          'updated_at': now.toIso8601String(),
          'last_synced_at': null,
        },
        {
          'id': const Uuid().v4(),
          'name': 'Ballpoint Pen Pack',
          'sku': 'BP001',
          'barcode': '123456789004',
          'description': 'Pack of 10 blue ink pens',
          'category': 'Stationery',
          'cost_price': 3.0,
          'selling_price': 7.0,
          'current_stock': 60,
          'min_stock_level': 10,
          'image_url': null,
          'created_at': now.toIso8601String(),
          'updated_at': now.toIso8601String(),
          'last_synced_at': null,
        },
        {
          'id': const Uuid().v4(),
          'name': 'Desk Lamp',
          'sku': 'DL001',
          'barcode': '123456789005',
          'description': 'LED desk lamp with adjustable brightness',
          'category': 'Office',
          'cost_price': 20.0,
          'selling_price': 35.0,
          'current_stock': 25,
          'min_stock_level': 5,
          'image_url': null,
          'created_at': now.toIso8601String(),
          'updated_at': now.toIso8601String(),
          'last_synced_at': null,
        },
        {
          'id': const Uuid().v4(),
          'name': 'Water Bottle',
          'sku': 'WB001',
          'barcode': '123456789006',
          'description': 'Stainless steel water bottle 750ml',
          'category': 'Accessories',
          'cost_price': 8.0,
          'selling_price': 15.0,
          'current_stock': 40,
          'min_stock_level': 10,
          'image_url': null,
          'created_at': now.toIso8601String(),
          'updated_at': now.toIso8601String(),
          'last_synced_at': null,
        },
      ];

      for (var product in sampleProducts) {
        await _db.insert('products', product);
      }
    }
  }

  Future<List<ProductModel>> getAllProducts() async {
    final results = await _db.query('products', orderBy: 'name ASC');
    return results.map((e) => ProductModel.fromJson(e)).toList();
  }

  Future<ProductModel?> getProductById(String id) async {
    final results = await _db.query('products', where: 'id = ?', whereArgs: [id]);
    if (results.isEmpty) return null;
    return ProductModel.fromJson(results.first);
  }

  Future<List<ProductModel>> searchProducts(String query) async {
    final results = await _db.query('products');
    final allProducts = results.map((e) => ProductModel.fromJson(e)).toList();
    return allProducts.where((p) =>
      p.name.toLowerCase().contains(query.toLowerCase()) ||
      p.sku.toLowerCase().contains(query.toLowerCase()) ||
      (p.barcode?.toLowerCase().contains(query.toLowerCase()) ?? false)
    ).toList();
  }

  Future<List<ProductModel>> getLowStockProducts() async {
    final results = await _db.query('products');
    final allProducts = results.map((e) => ProductModel.fromJson(e)).toList();
    return allProducts.where((p) => p.currentStock <= p.minStockLevel).toList();
  }

  Future<List<String>> getCategories() async {
    final results = await _db.query('products');
    final categories = results.map((e) => e['category'] as String).toSet().toList();
    categories.sort();
    return categories;
  }

  Future<void> createProduct(ProductModel product) async {
    await _db.insert('products', product.toJson());
  }

  Future<void> updateProduct(ProductModel product) async {
    final updated = product.copyWith(updatedAt: DateTime.now());
    await _db.update(
      'products',
      updated.toJson(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  Future<void> deleteProduct(String id) async {
    await _db.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> updateStock(String productId, int newStock) async {
    final product = await getProductById(productId);
    if (product != null) {
      final updated = product.copyWith(
        currentStock: newStock,
        updatedAt: DateTime.now(),
      );
      await updateProduct(updated);
    }
  }
}
