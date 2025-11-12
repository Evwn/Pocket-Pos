class ProductModel {
  final String id;
  final String name;
  final String sku;
  final String? barcode;
  final String description;
  final String category;
  final double costPrice;
  final double sellingPrice;
  final int currentStock;
  final int minStockLevel;
  final String? imageUrl;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? lastSyncedAt;

  ProductModel({
    required this.id,
    required this.name,
    required this.sku,
    this.barcode,
    required this.description,
    required this.category,
    required this.costPrice,
    required this.sellingPrice,
    required this.currentStock,
    required this.minStockLevel,
    this.imageUrl,
    required this.createdAt,
    required this.updatedAt,
    this.lastSyncedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'sku': sku,
    'barcode': barcode,
    'description': description,
    'category': category,
    'cost_price': costPrice,
    'selling_price': sellingPrice,
    'current_stock': currentStock,
    'min_stock_level': minStockLevel,
    'image_url': imageUrl,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
    'last_synced_at': lastSyncedAt?.toIso8601String(),
  };

  factory ProductModel.fromJson(Map<String, dynamic> json) => ProductModel(
    id: json['id'] as String,
    name: json['name'] as String,
    sku: json['sku'] as String,
    barcode: json['barcode'] as String?,
    description: json['description'] as String,
    category: json['category'] as String,
    costPrice: (json['cost_price'] as num).toDouble(),
    sellingPrice: (json['selling_price'] as num).toDouble(),
    currentStock: json['current_stock'] as int,
    minStockLevel: json['min_stock_level'] as int,
    imageUrl: json['image_url'] as String?,
    createdAt: DateTime.parse(json['created_at'] as String),
    updatedAt: DateTime.parse(json['updated_at'] as String),
    lastSyncedAt: json['last_synced_at'] != null ? DateTime.parse(json['last_synced_at'] as String) : null,
  );

  ProductModel copyWith({
    String? id,
    String? name,
    String? sku,
    String? barcode,
    String? description,
    String? category,
    double? costPrice,
    double? sellingPrice,
    int? currentStock,
    int? minStockLevel,
    String? imageUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastSyncedAt,
  }) => ProductModel(
    id: id ?? this.id,
    name: name ?? this.name,
    sku: sku ?? this.sku,
    barcode: barcode ?? this.barcode,
    description: description ?? this.description,
    category: category ?? this.category,
    costPrice: costPrice ?? this.costPrice,
    sellingPrice: sellingPrice ?? this.sellingPrice,
    currentStock: currentStock ?? this.currentStock,
    minStockLevel: minStockLevel ?? this.minStockLevel,
    imageUrl: imageUrl ?? this.imageUrl,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
  );
}
