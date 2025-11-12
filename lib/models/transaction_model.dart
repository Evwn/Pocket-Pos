import 'dart:convert';

class TransactionItem {
  final String productId;
  final String productName;
  final int quantity;
  final double price;
  final double subtotal;

  TransactionItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.price,
    required this.subtotal,
  });

  Map<String, dynamic> toJson() => {
    'product_id': productId,
    'product_name': productName,
    'quantity': quantity,
    'price': price,
    'subtotal': subtotal,
  };

  factory TransactionItem.fromJson(Map<String, dynamic> json) => TransactionItem(
    productId: json['product_id'] as String,
    productName: json['product_name'] as String,
    quantity: json['quantity'] as int,
    price: (json['price'] as num).toDouble(),
    subtotal: (json['subtotal'] as num).toDouble(),
  );
}

class TransactionModel {
  final String id;
  final String transactionNumber;
  final String cashierId;
  final String cashierName;
  final List<TransactionItem> items;
  final double subtotal;
  final double tax;
  final double discount;
  final double total;
  final String paymentMethod;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? lastSyncedAt;

  TransactionModel({
    required this.id,
    required this.transactionNumber,
    required this.cashierId,
    required this.cashierName,
    required this.items,
    required this.subtotal,
    required this.tax,
    required this.discount,
    required this.total,
    required this.paymentMethod,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.lastSyncedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'transaction_number': transactionNumber,
    'cashier_id': cashierId,
    'cashier_name': cashierName,
    'items': jsonEncode(items.map((e) => e.toJson()).toList()),
    'subtotal': subtotal,
    'tax': tax,
    'discount': discount,
    'total': total,
    'payment_method': paymentMethod,
    'status': status,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
    'last_synced_at': lastSyncedAt?.toIso8601String(),
  };

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    final itemsJson = json['items'] is String 
        ? jsonDecode(json['items'] as String) as List
        : json['items'] as List;
    return TransactionModel(
      id: json['id'] as String,
      transactionNumber: json['transaction_number'] as String,
      cashierId: json['cashier_id'] as String,
      cashierName: json['cashier_name'] as String,
      items: itemsJson.map((e) => TransactionItem.fromJson(e as Map<String, dynamic>)).toList(),
      subtotal: (json['subtotal'] as num).toDouble(),
      tax: (json['tax'] as num).toDouble(),
      discount: (json['discount'] as num).toDouble(),
      total: (json['total'] as num).toDouble(),
      paymentMethod: json['payment_method'] as String,
      status: json['status'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      lastSyncedAt: json['last_synced_at'] != null ? DateTime.parse(json['last_synced_at'] as String) : null,
    );
  }

  TransactionModel copyWith({
    String? id,
    String? transactionNumber,
    String? cashierId,
    String? cashierName,
    List<TransactionItem>? items,
    double? subtotal,
    double? tax,
    double? discount,
    double? total,
    String? paymentMethod,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastSyncedAt,
  }) => TransactionModel(
    id: id ?? this.id,
    transactionNumber: transactionNumber ?? this.transactionNumber,
    cashierId: cashierId ?? this.cashierId,
    cashierName: cashierName ?? this.cashierName,
    items: items ?? this.items,
    subtotal: subtotal ?? this.subtotal,
    tax: tax ?? this.tax,
    discount: discount ?? this.discount,
    total: total ?? this.total,
    paymentMethod: paymentMethod ?? this.paymentMethod,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
  );
}
