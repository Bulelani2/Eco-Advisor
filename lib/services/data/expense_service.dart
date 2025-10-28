// lib/services/data/expense_service.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:eco_advisor_mobile/core/constants.dart';
import 'package:eco_advisor_mobile/models/expense.dart';

// State represents the list of all expenses
class ExpenseService extends AsyncNotifier<List<Expense>> {
  
  Box<Expense>? _expenseBox;
  
  // Helper to ensure the box is ready
  Box<Expense> get expenseBox {
    if (_expenseBox == null) {
      throw StateError('Expense Box not initialized.');
    }
    return _expenseBox!;
  }

  @override
  Future<List<Expense>> build() async {
    _expenseBox = await Hive.openBox<Expense>(kExpenseBox);
    return _expenseBox!.values.toList();
  }

  // Logs the structured data from the Gemini function call
  Future<void> logExpenseFromFunctionCall({
    required Map<String, dynamic> functionArgs,
    required String traderId,
  }) async {
    if (_expenseBox == null) {
      print('Hive expense box not ready. Aborting log.');
      return; 
    }

    final category = functionArgs['category'] as String? ?? 'General';
    final amount = (functionArgs['amount'] as num?)?.toDouble() ?? 0.0;
    final description = functionArgs['description'] as String? ?? '';

    final expense = Expense(
      id: const Uuid().v4(), 
      traderId: traderId, 
      category: category, 
      amount: amount, 
      description: description,
      timestamp: DateTime.now(), 
      isSynced: false,
    );
    
    await expenseBox.put(expense.id, expense);
    
    // TODO: Queue for remote sync
    
    // Update Riverpod state for UI refresh
    state = AsyncData(expenseBox.values.toList());
  }
}

final expenseServiceProvider = 
  AsyncNotifierProvider<ExpenseService, List<Expense>>(ExpenseService.new);