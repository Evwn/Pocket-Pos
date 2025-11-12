class StockMovementModel {
  final String id;
  final String productId;
  final String productName;
  final String movementType;
  final int quantity;
  final int previousStock;
  final int newStock;
  final String reason;
  final String userId;
  final String userName;
  final DateTime createdAt;
  final DateTime? lastSyncedAt;

  StockMovementModel({
    required this.id,
    required this.productId,
    required this.productName,
    required this.movementType,
    required this.quantity,
    required this.previousStock,
    required this.newStock,
    required this.reason,
    required this.userId,
    required this.userName,
    required this.createdAt,
    this.lastSyncedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'product_id': productId,
    'product_name': productName,
    'movement_type': movementType,
    'quantity': quantity,
    'previous_stock': previousStock,
    'new_stock': newStock,
    'reason': reason,
    'user_id': userId,
    'user_name': userName,
    'created_at': createdAt.toIso8601String(),
    'last_synced_at': lastSyncedAt?.toIso8601String(),
  };

  factory StockMovementModel.fromJson(Map<String, dynamic> json) => StockMovementModel(
    id: json['id'] as String,
    productId: json['product_id'] as String,
    productName: json['product_name'] as String,
    movementType: json['movement_type'] as String,
    quantity: json['quantity'] as int,
    previousStock: json['previous_stock'] as int,
    newStock: json['new_stock'] as int,
    reason: json['reason'] as String,
    userId: json['user_id'] as String,
    userName: json['user_name'] as String,
    createdAt: DateTime.parse(json['created_at'] as String),
    lastSyncedAt: json['last_synced_at'] != null ? DateTime.parse(json['last_synced_at'] as String) : null,
  );

  StockMovementModel copyWith({
    String? id,
    String? productId,
    String? productName,
    String? movementType,
    int? quantity,
    int? previousStock,
    int? newStock,
    String? reason,
    String? userId,
    String? userName,
    DateTime? createdAt,
    DateTime? lastSyncedAt,
  }) => StockMovementModel(
    id: id ?? this.id,
    productId: productId ?? this.productId,
    productName: productName ?? this.productName,
    movementType: movementType ?? this.movementType,
    quantity: quantity ?? this.quantity,
    previousStock: previousStock ?? this.previousStock,
    newStock: newStock ?? this.newStock,
    reason: reason ?? this.reason,
    userId: userId ?? this.userId,
    userName: userName ?? this.userName,
    createdAt: createdAt ?? this.createdAt,
    lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
  );
}
