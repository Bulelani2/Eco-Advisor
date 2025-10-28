// lib/models/transaction.dart

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hive/hive.dart';

part 'transaction.freezed.dart';
part 'transaction.g.dart';

@HiveType(typeId: 3)
enum TransactionType {
  @JsonValue('STOCK_IN')
  @HiveField(0)
  stockIn,
  
  @JsonValue('SALE')
  @HiveField(1)
  sale,
  
  @JsonValue('SPOILAGE')
  @HiveField(2)
  spoilage,
}

@freezed
@HiveType(typeId: 10) 
class Transaction with _$Transaction {
  const factory Transaction({
    @HiveField(0) required String id, 
    @HiveField(1) required String traderId,
    // Note: We link to a product by name/ID for simplicity here
    @HiveField(2) required String productName, 
    @HiveField(3) required int quantity,
    @HiveField(4) required TransactionType type,
    @HiveField(5) double? pricePerUnit, 
    @HiveField(6) required DateTime timestamp,
    @HiveField(7) @Default(false) bool isSynced, 
    @HiveField(8) @Default('') String unit,
  }) = _Transaction;

  factory Transaction.fromJson(Map<String, dynamic> json) => _$TransactionFromJson(json);
}

// NOTE: You would also need lib/models/product.dart and lib/models/trader_profile.dart
// modeled similarly with @freezed, @HiveType, and @JsonSerializable setup.