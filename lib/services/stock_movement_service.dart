import 'package:pocketbranch/models/stock_movement_model.dart';
import 'package:pocketbranch/services/database_service.dart';
import 'package:pocketbranch/services/auth_service.dart';
import 'package:uuid/uuid.dart';

class StockMovementService {
  static final StockMovementService _instance = StockMovementService._internal();
  factory StockMovementService() => _instance;
  StockMovementService._internal();

  final DatabaseService _db = DatabaseService();
  final AuthService _authService = AuthService();

  Future<List<StockMovementModel>> getAllMovements() async {
    final results = await _db.query('stock_movements', orderBy: 'created_at DESC');
    return results.map((e) => StockMovementModel.fromJson(e)).toList();
  }

  Future<List<StockMovementModel>> getMovementsByProduct(String productId) async {
    final results = await _db.query('stock_movements', where: 'product_id = ?', whereArgs: [productId], orderBy: 'created_at DESC');
    return results.map((e) => StockMovementModel.fromJson(e)).toList();
  }

  Future<List<StockMovementModel>> getMovementsByDateRange(DateTime start, DateTime end) async {
    final results = await _db.query('stock_movements');
    final allMovements = results.map((e) => StockMovementModel.fromJson(e)).toList();
    return allMovements.where((m) =>
      m.createdAt.isAfter(start) && m.createdAt.isBefore(end)
    ).toList();
  }

  Future<void> createMovement({
    required String productId,
    required String productName,
    required String movementType,
    required int quantity,
    required int previousStock,
    required int newStock,
    required String reason,
  }) async {
    final user = _authService.currentUser!;
    final movement = StockMovementModel(
      id: const Uuid().v4(),
      productId: productId,
      productName: productName,
      movementType: movementType,
      quantity: quantity,
      previousStock: previousStock,
      newStock: newStock,
      reason: reason,
      userId: user.id,
      userName: user.name,
      createdAt: DateTime.now(),
    );

    await _db.insert('stock_movements', movement.toJson());
  }
}
