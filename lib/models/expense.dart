// lib/models/expense.dart

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hive/hive.dart';

part 'expense.freezed.dart';
part 'expense.g.dart';

@freezed
@HiveType(typeId: 11) // Using a new, unused typeId
class Expense with _$Expense {
  const factory Expense({
    @HiveField(0) required String id, 
    @HiveField(1) required String traderId,
    @HiveField(2) required String category, 
    @HiveField(3) required double amount,
    @HiveField(4) @Default('') String description,
    @HiveField(5) required DateTime timestamp,
    @HiveField(6) @Default(false) bool isSynced, 
  }) = _Expense;

  factory Expense.fromJson(Map<String, dynamic> json) => _$ExpenseFromJson(json);
}