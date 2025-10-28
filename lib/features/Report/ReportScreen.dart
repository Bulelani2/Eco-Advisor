// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:eco_advisor_mobile/services/data/data_sync_service.dart';
// import 'package:eco_advisor_mobile/models/transaction.dart';

// // Helper class for displaying aggregated data on the report screen
// class ProductSummary {
//   final String productName;
//   final int totalQuantity; // Net quantity (Stock In - Sale - Spoilage)
//   final double? totalRevenue; // Revenue from Sale transactions

//   ProductSummary({
//     required this.productName,
//     required this.totalQuantity,
//     this.totalRevenue,
//   });
// }

// class ReportScreen extends ConsumerWidget {
//   const ReportScreen({super.key});

//   // Helper method to aggregate transactions into ProductSummary objects
//   List<ProductSummary> _getAggregatedSummary(List<Transaction> transactions) {
//     // Quantities must be Int to match the Transaction model definition
//     final Map<String, int> quantityMap = {}; 
//     final Map<String, double> revenueMap = {};

//     for (final tx in transactions) {
//       final name = tx.productName;
      
//       // 1. Aggregate NET Quantity (Stock In - Sale - Spoilage)
//       // tx.quantity is guaranteed to be an int now.
//       final int quantity = tx.quantity; 

//       if (tx.type == TransactionType.stockIn) {
//         quantityMap[name] = (quantityMap[name] ?? 0) + quantity;
//       } else if (tx.type == TransactionType.sale || tx.type == TransactionType.spoilage) {
//         quantityMap[name] = (quantityMap[name] ?? 0) - quantity;
//       }
      
//       // 2. Aggregate Revenue (only from 'sale' transactions with a price)
//       if (tx.type == TransactionType.sale && tx.pricePerUnit != null) {
//         final revenue = quantity * tx.pricePerUnit!;
//         revenueMap[name] = (revenueMap[name] ?? 0) + revenue;
//       }
//     }

//     // Filter out items with a net quantity of 0 (or less) and convert to summary objects
//     return quantityMap.keys.where((name) => quantityMap[name]! > 0).map((name) {
//       return ProductSummary(
//         productName: name,
//         totalQuantity: quantityMap[name]!,
//         totalRevenue: revenueMap[name],
//       );
//     }).toList();
//   }

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final transactionsAsync = ref.watch(dataSyncServiceProvider);

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Inventory Reports'),
//         backgroundColor: Colors.teal,
//         foregroundColor: Colors.white,
//       ),
//       body: transactionsAsync.when(
//         loading: () => const Center(child: CircularProgressIndicator(color: Colors.teal)),
//         error: (e, s) => Center(child: Text('Error loading data: $e')),
//         data: (transactions) {
//           // Cast the generic List<dynamic> from the provider to List<Transaction>
//           final List<Transaction> transactionList = transactions.cast<Transaction>();

//           if (transactionList.isEmpty) {
//             return Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   const Icon(Icons.inventory_2, size: 80, color: Colors.grey),
//                   const SizedBox(height: 16),
//                   Text(
//                     'No transactions logged yet.',
//                     style: Theme.of(context).textTheme.headlineSmall,
//                   ),
//                   const SizedBox(height: 8),
//                   Text(
//                     'Use the Chat screen to log your inventory.',
//                     style: Theme.of(context).textTheme.bodyMedium,
//                   ),
//                 ],
//               ),
//             );
//           }

//           final summary = _getAggregatedSummary(transactionList);

//           if (summary.isEmpty) {
//              return Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   const Icon(Icons.list_alt, size: 80, color: Colors.grey),
//                   const SizedBox(height: 16),
//                   Text(
//                     'All stock is depleted or accounted for.',
//                     style: Theme.of(context).textTheme.headlineSmall,
//                     textAlign: TextAlign.center,
//                   ),
//                   const SizedBox(height: 8),
//                   Text(
//                     'Your net inventory is currently zero.',
//                     style: Theme.of(context).textTheme.bodyMedium,
//                   ),
//                 ],
//               ),
//             );
//           }

//           return ListView(
//             padding: const EdgeInsets.all(16.0),
//             children: [
//               Text(
//                 'Current Net Inventory Summary (${summary.length} Products)',
//                 style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: Colors.teal),
//               ),
//               const Divider(height: 24),
              
//               ...summary.map((item) => Card(
//                 elevation: 2,
//                 margin: const EdgeInsets.only(bottom: 10),
//                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//                 child: ListTile(
//                   leading: const Icon(Icons.storage, color: Colors.teal),
//                   title: Text(
//                     item.productName,
//                     style: const TextStyle(fontWeight: FontWeight.bold),
//                   ),
//                   subtitle: item.totalRevenue != null && item.totalRevenue! > 0
//                       ? Text('Total Sales Revenue: \$${item.totalRevenue!.toStringAsFixed(2)}')
//                       : const Text('No revenue data (Buy/Spoilage or no price logged)'),
//                   trailing: Chip(
//                     label: Text('${item.totalQuantity} Left', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
//                     backgroundColor: Colors.teal.shade400,
//                   ),
//                 ),
//               )).toList(),
//             ],
//           );
//         },
//       ),
//     );
//   }
// }


// lib/features/Report/ReportScreen.dart

import 'package:eco_advisor_mobile/core/constants.dart';
import 'package:eco_advisor_mobile/services/data/expense_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:eco_advisor_mobile/services/data/data_sync_service.dart';
import 'package:eco_advisor_mobile/models/transaction.dart';
import 'package:eco_advisor_mobile/models/expense.dart';
import 'package:eco_advisor_mobile/main.dart'; // For kExpenseBox

// Helper class for displaying aggregated data on the report screen
class ProductSummary {
  final String productName;
  final int totalQuantity; // Net quantity (Stock In - Sale - Spoilage)
  // FIX: These are now non-nullable and default to 0.0
  final double totalRevenue; // Revenue from Sale transactions
  final double totalStockCost; // Total cost of Stock In

  ProductSummary({
    required this.productName,
    required this.totalQuantity,
    this.totalRevenue = 0.0, // Default value eliminates null check errors
    this.totalStockCost = 0.0, // Default value eliminates null check errors
  });
}

// Aggregation result for the entire business, including expenses
class BusinessReport {
  final List<ProductSummary> productSummaries;
  final double totalRevenue;
  final double totalStockCost;
  final double totalOtherExpenses;
  final double netProfitEstimate;

  BusinessReport({
    required this.productSummaries,
    required this.totalRevenue,
    required this.totalStockCost,
    required this.totalOtherExpenses,
    required this.netProfitEstimate,
  });
}

// Provider to hold the comprehensive BusinessReport
final businessReportProvider = FutureProvider<BusinessReport>((ref) async {
  // 1. Fetch all transactions (Inventory/Sales)
  // We use .valueOrNull to safely access the data from the AsyncValue
  final transactions = ref.watch(dataSyncServiceProvider).valueOrNull ?? [];

  // 2. Fetch all expenses (Other Costs)
  // FIX: WATCH the expense provider to rebuild when expenses change
  final expenses = ref.watch(expenseServiceProvider).valueOrNull ?? [];

  // --- Transaction Aggregation ---
  final Map<String, ProductSummary> summaryMap = {};
  double totalRevenue = 0.0;
  double totalStockCost = 0.0;

  for (final tx in transactions) {
    final name = tx.productName;
    
    // Initialize or get existing summary. Defaults handle the non-null fields.
    final current = summaryMap[name] ?? ProductSummary(productName: name, totalQuantity: 0);

    // Get current aggregated values (now guaranteed non-nullable)
    int netQuantity = current.totalQuantity;
    double revenue = current.totalRevenue;
    double cost = current.totalStockCost;
    
    final double totalValue = tx.quantity * (tx.pricePerUnit ?? 0.0);

    if (tx.type == TransactionType.stockIn) {
      netQuantity += tx.quantity;
      cost += totalValue;
      totalStockCost += totalValue; // Accumulate total cost of goods
    } else if (tx.type == TransactionType.sale) {
      netQuantity -= tx.quantity;
      revenue += totalValue;
      totalRevenue += totalValue; // Accumulate total revenue
    } else if (tx.type == TransactionType.spoilage) {
      netQuantity -= tx.quantity;
    }
    
    // Store the updated summary back in the map
    summaryMap[name] = ProductSummary(
      productName: name,
      totalQuantity: netQuantity,
      totalRevenue: revenue,
      totalStockCost: cost,
    );
  }
  
  // --- Expense Aggregation ---
  // This fold is safe because Expense.amount is a non-nullable double
  final totalOtherExpenses = expenses.fold<double>(0.0, (sum, expense) => sum + expense.amount);
  
  // --- Final Calculations ---
  final netProfitEstimate = totalRevenue - totalStockCost - totalOtherExpenses;

  // Filter out products with zero activity and return the final report
  return BusinessReport(
    productSummaries: summaryMap.values.where((s) => s.totalQuantity > 0 || s.totalRevenue > 0.0 || s.totalStockCost > 0.0).toList(),
    totalRevenue: totalRevenue,
    totalStockCost: totalStockCost,
    totalOtherExpenses: totalOtherExpenses,
    netProfitEstimate: netProfitEstimate,
  );
});


class ReportScreen extends ConsumerWidget {
  const ReportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportAsync = ref.watch(businessReportProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Business Reports'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: reportAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error loading report: $e')),
        data: (report) {
          if (report.productSummaries.isEmpty && report.totalOtherExpenses == 0.0) {
            return const Center(
              child: Text(
                'Log your first Sale or Expense to see a report!',
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            );
          }
          
          return ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              // ----------------------------------------------------
              // 1. HIGH-LEVEL BUSINESS SUMMARY 
              // ----------------------------------------------------
              Text(
                'Financial Health Summary',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: Colors.teal.shade700),
              ),
              const Divider(height: 16, thickness: 2),

              _buildSummaryCard(
                context, 
                title: 'Total Revenue', 
                amount: report.totalRevenue, 
                icon: Icons.paid, 
                color: Colors.green.shade600
              ),
              _buildSummaryCard(
                context, 
                title: 'Total Expenses (Stock Cost)', 
                amount: report.totalStockCost, 
                icon: Icons.shopping_cart, 
                color: Colors.red.shade400
              ),
              _buildSummaryCard(
                context, 
                title: 'Total Other Expenses', 
                amount: report.totalOtherExpenses, 
                icon: Icons.directions_bus, 
                color: Colors.orange.shade400
              ),
              _buildSummaryCard(
                context, 
                title: 'Estimated Net Profit', 
                amount: report.netProfitEstimate, 
                icon: Icons.trending_up, 
                color: report.netProfitEstimate >= 0 ? Colors.teal : Colors.red,
                isBold: true
              ),
              const SizedBox(height: 30),

              // ----------------------------------------------------
              // 2. INVENTORY SUMMARY
              // ----------------------------------------------------
              Text(
                'Current Inventory & Product Breakdown (${report.productSummaries.length} Products)',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: Colors.teal.shade700),
              ),
              const Divider(height: 24),
              
              ...report.productSummaries.map((item) => Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                child: ListTile(
                  leading: const Icon(Icons.storage, color: Colors.teal),
                  title: Text(
                    item.productName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Sales Revenue: R${item.totalRevenue.toStringAsFixed(2)}'),
                      Text('Stock Cost: R${item.totalStockCost.toStringAsFixed(2)}', style: const TextStyle(color: Colors.grey)),
                    ],
                  ),
                  trailing: Chip(
                    label: Text('${item.totalQuantity} Left', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                    backgroundColor: Colors.teal.shade400,
                  ),
                ),
              )).toList(),
            ],
          );
        },
      ),
    );
  }

  // Helper widget for the financial summary cards
  Widget _buildSummaryCard(BuildContext context, {required String title, required double amount, required IconData icon, required Color color, bool isBold = false}) {
    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                  fontSize: 16,
                  color: isBold ? Colors.black87 : Colors.black54,
                ),
              ),
            ),
            Text(
              'R${amount.toStringAsFixed(2)}',
              style: TextStyle(
                fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
                fontSize: 18,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
