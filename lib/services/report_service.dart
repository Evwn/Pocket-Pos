import 'package:pocketbranch/models/transaction_model.dart';
import 'package:pocketbranch/models/product_model.dart';
import 'package:pocketbranch/models/stock_movement_model.dart';
import 'package:pocketbranch/services/transaction_service.dart';
import 'package:pocketbranch/services/product_service.dart';
import 'package:pocketbranch/services/stock_movement_service.dart';

class ReportData {
  final double totalRevenue;
  final double totalCost;
  final double profit;
  final double profitMargin;
  final int transactionCount;
  final List<TransactionModel> transactions;

  ReportData({
    required this.totalRevenue,
    required this.totalCost,
    required this.profit,
    required this.profitMargin,
    required this.transactionCount,
    required this.transactions,
  });
}

class ReportService {
  static final ReportService _instance = ReportService._internal();
  factory ReportService() => _instance;
  ReportService._internal();

  final TransactionService _transactionService = TransactionService();
  final ProductService _productService = ProductService();
  final StockMovementService _stockMovementService = StockMovementService();

  Future<ReportData> getProfitLossReport({DateTime? startDate, DateTime? endDate}) async {
    List<TransactionModel> transactions;
    if (startDate != null && endDate != null) {
      transactions = await _transactionService.getTransactionsByDateRange(startDate, endDate);
    } else {
      transactions = await _transactionService.getAllTransactions();
    }

    double totalRevenue = 0;
    double totalCost = 0;

    for (var transaction in transactions) {
      totalRevenue += transaction.total;
      for (var item in transaction.items) {
        final product = await _productService.getProductById(item.productId);
        if (product != null) {
          totalCost += product.costPrice * item.quantity;
        }
      }
    }

    final profit = totalRevenue - totalCost;
    final profitMargin = totalRevenue > 0 ? (profit / totalRevenue) * 100 : 0.0;

    return ReportData(
      totalRevenue: totalRevenue,
      totalCost: totalCost,
      profit: profit,
      profitMargin: profitMargin,
      transactionCount: transactions.length,
      transactions: transactions,
    );
  }

  Future<List<StockMovementModel>> getStockMovementReport({DateTime? startDate, DateTime? endDate}) async {
    if (startDate != null && endDate != null) {
      return await _stockMovementService.getMovementsByDateRange(startDate, endDate);
    }
    return await _stockMovementService.getAllMovements();
  }

  Future<List<ProductModel>> getStockLevelsReport() async {
    return await _productService.getAllProducts();
  }

  Future<List<ProductModel>> getLowStockReport() async {
    return await _productService.getLowStockProducts();
  }

  Future<Map<String, dynamic>> getDashboardStats() async {
    final products = await _productService.getAllProducts();
    final transactions = await _transactionService.getAllTransactions();
    final lowStockProducts = await _productService.getLowStockProducts();
    
    final todayStart = DateTime.now().subtract(const Duration(days: 1));
    final todayTransactions = await _transactionService.getTransactionsByDateRange(todayStart, DateTime.now());
    final todaySales = todayTransactions.fold(0.0, (sum, t) => sum + t.total);

    return {
      'total_products': products.length,
      'total_transactions': transactions.length,
      'low_stock_count': lowStockProducts.length,
      'today_sales': todaySales,
      'today_transactions': todayTransactions.length,
    };
  }
}
