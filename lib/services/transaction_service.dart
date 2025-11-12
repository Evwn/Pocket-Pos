import 'package:pocketbranch/models/transaction_model.dart';
import 'package:pocketbranch/services/database_service.dart';
import 'package:pocketbranch/services/product_service.dart';
import 'package:pocketbranch/services/stock_movement_service.dart';
import 'package:pocketbranch/services/auth_service.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';

class TransactionService {
  static final TransactionService _instance = TransactionService._internal();
  factory TransactionService() => _instance;
  TransactionService._internal();

  final DatabaseService _db = DatabaseService();
  final ProductService _productService = ProductService();
  final StockMovementService _stockMovementService = StockMovementService();
  final AuthService _authService = AuthService();

  Future<List<TransactionModel>> getAllTransactions() async {
    final results = await _db.query('transactions', orderBy: 'created_at DESC');
    return results.map((e) => TransactionModel.fromJson(e)).toList();
  }

  Future<List<TransactionModel>> getTransactionsByDateRange(DateTime start, DateTime end) async {
    final results = await _db.query('transactions');
    final allTransactions = results.map((e) => TransactionModel.fromJson(e)).toList();
    return allTransactions.where((t) =>
      t.createdAt.isAfter(start) && t.createdAt.isBefore(end)
    ).toList();
  }

  Future<List<TransactionModel>> getTransactionsByCashier(String cashierId) async {
    final results = await _db.query('transactions', where: 'cashier_id = ?', whereArgs: [cashierId], orderBy: 'created_at DESC');
    return results.map((e) => TransactionModel.fromJson(e)).toList();
  }

  Future<TransactionModel?> getTransactionById(String id) async {
    final results = await _db.query('transactions', where: 'id = ?', whereArgs: [id]);
    if (results.isEmpty) return null;
    return TransactionModel.fromJson(results.first);
  }

  Future<String> createTransaction({
    required List<TransactionItem> items,
    required double subtotal,
    required double tax,
    required double discount,
    required double total,
    required String paymentMethod,
  }) async {
    final now = DateTime.now();
    final transactionNumber = 'TXN${DateFormat('yyyyMMddHHmmss').format(now)}';
    final user = _authService.currentUser!;

    final transaction = TransactionModel(
      id: const Uuid().v4(),
      transactionNumber: transactionNumber,
      cashierId: user.id,
      cashierName: user.name,
      items: items,
      subtotal: subtotal,
      tax: tax,
      discount: discount,
      total: total,
      paymentMethod: paymentMethod,
      status: 'completed',
      createdAt: now,
      updatedAt: now,
    );

    await _db.insert('transactions', transaction.toJson());

    for (var item in items) {
      final product = await _productService.getProductById(item.productId);
      if (product != null) {
        final newStock = product.currentStock - item.quantity;
        await _productService.updateStock(item.productId, newStock);
        
        await _stockMovementService.createMovement(
          productId: item.productId,
          productName: item.productName,
          movementType: 'sale',
          quantity: item.quantity,
          previousStock: product.currentStock,
          newStock: newStock,
          reason: 'Sale - $transactionNumber',
        );
      }
    }

    return transaction.id;
  }

  Future<double> getTotalSales({DateTime? startDate, DateTime? endDate}) async {
    List<TransactionModel> transactions;
    if (startDate != null && endDate != null) {
      transactions = await getTransactionsByDateRange(startDate, endDate);
    } else {
      transactions = await getAllTransactions();
    }
    return transactions.fold<double>(0.0, (sum, t) => sum + t.total);
  }

  Future<int> getTransactionCount({DateTime? startDate, DateTime? endDate}) async {
    List<TransactionModel> transactions;
    if (startDate != null && endDate != null) {
      transactions = await getTransactionsByDateRange(startDate, endDate);
    } else {
      transactions = await getAllTransactions();
    }
    return transactions.length;
  }
}
