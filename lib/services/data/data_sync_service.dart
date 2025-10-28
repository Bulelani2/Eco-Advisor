// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:hive_flutter/hive_flutter.dart';
// import 'package:uuid/uuid.dart';
// import 'package:eco_advisor_mobile/core/constants.dart'; // Assuming kTransactionBox is here
// import 'package:eco_advisor_mobile/models/transaction.dart';
// // Note: hive_initializer.dart import is no longer needed here after main.dart update

// // State represents the data visible to the UI
// class DataSyncService extends AsyncNotifier<List<Transaction>> {
  
//   // Changed to nullable to be initialized within build()
//   Box<Transaction>? _transactionBox;
  
//   // Placeholder for the currently authenticated user ID
//   final String _currentTraderId = 'user-trader-123'; 
  
//   // Helper to ensure the box is ready before access
//   Box<Transaction> get transactionBox {
//     if (_transactionBox == null) {
//       throw StateError('Transaction Box not initialized. Check DataSyncService build method.');
//     }
//     return _transactionBox!;
//   }

//   @override
//   Future<List<Transaction>> build() async {
//     // FIX: Instead of watching a provider, we now explicitly open the box,
//     // as Hive.initFlutter() is already called in main.dart.
//     _transactionBox = await Hive.openBox<Transaction>(kTransactionBox);
    
//     // Return all local transactions
//     return _transactionBox!.values.toList();
//   }

//   // Logs the structured data received from the Gemini function call
//   Future<void> logTransactionFromFunctionCall({
//     required Map<String, dynamic> functionArgs,
//     required String traderId, // Placeholder for authenticated user ID
//   }) async {
//     // Check if box is ready before proceeding
//     if (_transactionBox == null) {
//       print('Hive box not ready. Aborting transaction log.');
//       return; 
//     }

//     final productName = functionArgs['product_name'] as String;
//     final quantity = (functionArgs['quantity'] as num?)?.toInt() ?? 0;
//     final unit = functionArgs['unit'] as String? ?? ''; 
//     final typeString = functionArgs['transaction_type'] as String;
//     final price = (functionArgs['price_per_unit'] as num?)?.toDouble();

//     // FIX: Correctly map typeString to your enum values (stockIn, sale, spoilage)
//     TransactionType type;
//     switch (typeString.toLowerCase()) {
//       case 'sell':
//       case 'sale':
//         type = TransactionType.sale;
//         break;
//       case 'buy':
//       case 'stock_in':
//         type = TransactionType.stockIn;
//         break;
//       case 'spoilage':
//       case 'loss':
//         type = TransactionType.spoilage;
//         break;
//       default:
//         type = TransactionType.spoilage; // Use spoilage as the most neutral fallback type
//     }
    
//     // 1. Create and save the new Transaction to Hive
//     final transaction = Transaction(
//       id: const Uuid().v4(), 
//       traderId: traderId, 
//       productName: productName, 
//       quantity: quantity, 
//       unit: unit, 
//       type: type, 
//       pricePerUnit: price, 
//       timestamp: DateTime.now(), 
//       isSynced: false,
//     );
//     await transactionBox.put(transaction.id, transaction);
    
//     // 2. Queue for remote sync (Django/Firebase)
//     syncUnsyncedData();

//     // 3. Update Riverpod state for UI refresh
//     state = AsyncData(transactionBox.values.toList());
//   }
  
//   // Method for AI-Driven Analytics
//   /// Calculates the total quantity of a specific product type across all transactions.
//   String getProductSummary({required String productName}) {
//     // Note: This method is designed to be called syncronously from HomeController,
//     // relying on the Riverpod state being initialized (state.value is used).
    
//     // Convert product name to lowercase for case-insensitive matching
//     final targetName = productName.toLowerCase();

//     // Access the current list of transactions (AsyncValue.data)
//     final transactions = state.value ?? [];
    
//     // Filter and aggregate
//     int totalQuantity = 0;
    
//     for (final tx in transactions) {
//       if (tx.productName.toLowerCase() == targetName) {
//         // Only count 'stockIn' (buy) for current inventory purposes
//         if (tx.type == TransactionType.stockIn) {
//           totalQuantity += tx.quantity;
//         } 
//         // Subtract 'sale' (sell) and 'spoilage' (loss)
//         else if (tx.type == TransactionType.sale || tx.type == TransactionType.spoilage) {
//           totalQuantity -= tx.quantity;
//         }
//       }
//     }

//     if (totalQuantity < 0) totalQuantity = 0; // Prevent negative inventory counts

//     if (totalQuantity == 0) {
//       return "You currently have no $productName logged in your inventory.";
//     }

//     // Attempt to infer a unit if one exists in the data
//     final unit = transactions
//         .firstWhere(
//           (tx) => tx.productName.toLowerCase() == targetName && tx.unit.isNotEmpty, 
//           orElse: () => Transaction(id: '', traderId: _currentTraderId, productName: '', quantity: 0, type: TransactionType.spoilage, timestamp: DateTime.now(), isSynced: false, unit: 'units')
//         )
//         .unit;
    
//     final unitDisplay = unit.isNotEmpty ? unit : 'units';

//     return "You have an estimated current inventory of $totalQuantity $unitDisplay of $productName.";
//   }

//   // Placeholder for API sync logic
//   Future<void> syncUnsyncedData() async {
//     // TODO: Implement DIO call to Django/Firebase API here
//     print('Initiating sync of unsynced transactions...');
    
//     // After successful sync: 
//     // update isSynced = true in Hive
//     // e.g., await transactionBox.put(tx.id, tx.copyWith(isSynced: true));
//   }
// }

// final dataSyncServiceProvider = 
//   AsyncNotifierProvider<DataSyncService, List<Transaction>>(DataSyncService.new);


import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:eco_advisor_mobile/core/constants.dart'; // Assuming kTransactionBox is here
import 'package:eco_advisor_mobile/models/transaction.dart';
// Note: hive_initializer.dart import is no longer needed here after main.dart update

// State represents the data visible to the UI
class DataSyncService extends AsyncNotifier<List<Transaction>> {
  
  // Changed to nullable to be initialized within build()
  Box<Transaction>? _transactionBox;
  
  // Placeholder for the currently authenticated user ID
  final String _currentTraderId = 'user-trader-123'; 
  
  // Helper to ensure the box is ready before access
  Box<Transaction> get transactionBox {
    if (_transactionBox == null) {
      throw StateError('Transaction Box not initialized. Check DataSyncService build method.');
    }
    return _transactionBox!;
  }

  @override
  Future<List<Transaction>> build() async {
    // FIX: Instead of watching a provider, we now explicitly open the box,
    // as Hive.initFlutter() is already called in main.dart.
    _transactionBox = await Hive.openBox<Transaction>(kTransactionBox);
    
    // Return all local transactions
    return _transactionBox!.values.toList();
  }

  // Logs the structured data received from the Gemini function call
  Future<void> logTransactionFromFunctionCall({
    required Map<String, dynamic> functionArgs,
    required String traderId, // Placeholder for authenticated user ID
  }) async {
    // Check if box is ready before proceeding
    if (_transactionBox == null) {
      print('Hive box not ready. Aborting transaction log.');
      return; 
    }

    // final productName = functionArgs['product_name'] as String;
    // final quantity = (functionArgs['quantity'] as num?)?.toInt() ?? 0;
    // // FIX: Changed lookup key from 'unit_of_measure' to 'unit'
    // final unit = functionArgs['unit'] as String? ?? ''; 
    // final typeString = functionArgs['transaction_type'] as String;
    // 1. Read the 'total_price' from the AI
    
    // ... inside logTransactionFromFunctionCall method ...
    final productName = functionArgs['product_name'] as String;
    final quantity = (functionArgs['quantity'] as num?)?.toInt() ?? 0;
    // FIX: Changed lookup key from 'unit_of_measure' to 'unit' to match Gemini tool schema
    final unit = functionArgs['unit'] as String? ?? ''; 
    final typeString = functionArgs['transaction_type'] as String;
// ... rest of the method
final totalPrice = (functionArgs['total_price'] as num?)?.toDouble();

    // 2. Calculate price_per_unit safely
    double? pricePerUnit;
    if (totalPrice != null && quantity > 0) {
      pricePerUnit = totalPrice / quantity;
    } else if (totalPrice != null && quantity == 0) {
      // Handle edge case where quantity is 0 or not provided, log total price as unit price
      pricePerUnit = totalPrice;
    } else {
      pricePerUnit = null;
    }

    // FIX: Correctly map typeString to your enum values (stockIn, sale, spoilage)
    TransactionType type;
    switch (typeString.toLowerCase()) {
      case 'sell':
      case 'sale':
        type = TransactionType.sale;
        break;
      case 'buy':
      case 'stock_in':
        type = TransactionType.stockIn;
        break;
      case 'spoilage':
      case 'loss':
        type = TransactionType.spoilage;
        break;
      default:
        type = TransactionType.spoilage; // Use spoilage as the most neutral fallback type
    }
    
    // 1. Create and save the new Transaction to Hive
    final transaction = Transaction(
      id: const Uuid().v4(), 
      traderId: traderId, 
      productName: productName, 
      quantity: quantity, 
      unit: unit, 
      type: type, 
      pricePerUnit: pricePerUnit, 
      timestamp: DateTime.now(), 
      isSynced: false,
    );
    await transactionBox.put(transaction.id, transaction);
    
    // 2. Queue for remote sync (Django/Firebase)
    syncUnsyncedData();

    // 3. Update Riverpod state for UI refresh
    state = AsyncData(transactionBox.values.toList());
  }
  
  // Method for AI-Driven Analytics
  /// Calculates the total quantity of a specific product type across all transactions.
  String getProductSummary({required String productName}) {
    // Note: This method is designed to be called syncronously from HomeController,
    // relying on the Riverpod state being initialized (state.value is used).
    
    // Convert product name to lowercase for case-insensitive matching
    final targetName = productName.toLowerCase();

    // Access the current list of transactions (AsyncValue.data)
    final transactions = state.value ?? [];
    
    // Filter and aggregate
    int totalQuantity = 0;
    
    for (final tx in transactions) {
      if (tx.productName.toLowerCase() == targetName) {
        // Only count 'stockIn' (buy) for current inventory purposes
        if (tx.type == TransactionType.stockIn) {
          totalQuantity += tx.quantity;
        } 
        // Subtract 'sale' (sell) and 'spoilage' (loss)
        else if (tx.type == TransactionType.sale || tx.type == TransactionType.spoilage) {
          totalQuantity -= tx.quantity;
        }
      }
    }

    if (totalQuantity < 0) totalQuantity = 0; // Prevent negative inventory counts

    if (totalQuantity == 0) {
      return "You currently have no $productName logged in your inventory.";
    }

    // Attempt to infer a unit if one exists in the data
    final unit = transactions
        .firstWhere(
          (tx) => tx.productName.toLowerCase() == targetName && tx.unit.isNotEmpty, 
          orElse: () => Transaction(id: '', traderId: _currentTraderId, productName: '', quantity: 0, type: TransactionType.spoilage, timestamp: DateTime.now(), isSynced: false, unit: 'units')
        )
        .unit;
    
    final unitDisplay = unit.isNotEmpty ? unit : 'units';

    return "You have an estimated current inventory of $totalQuantity $unitDisplay of $productName.";
  }

  // Placeholder for API sync logic
  Future<void> syncUnsyncedData() async {
    // TODO: Implement DIO call to Django/Firebase API here
    print('Initiating sync of unsynced transactions...');
    
    // After successful sync: 
    // update isSynced = true in Hive
    // e.g., await transactionBox.put(tx.id, tx.copyWith(isSynced: true));
  }
}

final dataSyncServiceProvider = 
  AsyncNotifierProvider<DataSyncService, List<Transaction>>(DataSyncService.new);
