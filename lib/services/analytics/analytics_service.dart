import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:eco_advisor_mobile/services/data/data_sync_service.dart';
import 'package:eco_advisor_mobile/services/ai/gemini_service.dart';
import 'package:eco_advisor_mobile/models/transaction.dart';

class AnalyticsService {
  final Ref _ref;

  AnalyticsService(this._ref);

  /// Fetches all transactions and sends them to the Gemini model for analysis
  /// based on the user's natural language query.
  Future<String> getAnalysisResponse(String userQuery) async {
    // 1. Fetch the latest list of transactions using the AsyncValue structure
    final transactionsAsync = _ref.read(dataSyncServiceProvider);
    
    // Safely extract the list from the AsyncValue.
    // We expect the provider to yield a List<Transaction>.
    // If the data is still loading or has an error, valueOrNull will be null.
    final List<Transaction> transactions = transactionsAsync.valueOrNull?.cast<Transaction>() ?? [];

    if (transactions.isEmpty) {
      // Check if the data is still loading
      if (transactionsAsync.isLoading) {
        return 'Eco-Advisor: I\'m still loading your historical data. Please wait a moment and try the query again.';
      }
      
      // If data is empty after loading
      return 'Eco-Advisor: I cannot perform analysis because you have not logged any transactions yet. Use the chat to log your first item!';
    }
    
    // 2. Format the data into a concise, readable string for the model
    final dataString = transactions.map((tx) {
      final totalValue = (tx.quantity * (tx.pricePerUnit ?? 0)).toStringAsFixed(2);
      
      return 'Type: ${tx.type.name.toUpperCase()}, '
             'Item: ${tx.productName}, '
             'Quantity: ${tx.quantity} ${tx.unit}, '
             'Price/Unit: ${tx.pricePerUnit ?? 'N/A'}, '
             'Total: $totalValue, '
             'Date: ${tx.timestamp.toIso8601String().substring(0, 10)}';
    }).join('\n');

    // 3. Construct the full prompt for the AI
    final fullPrompt = 
      'You are an expert data analyst. Based on the inventory transaction data provided below, '
      'provide a direct, concise, and professional answer to the user\'s query. '
      'Data fields include Type, Item, Quantity, Unit, Price/Unit, and Date.\n'
      '------------------\n'
      '$dataString\n'
      '------------------\n'
      'User Query: "$userQuery"';

    // 4. Call Gemini's dedicated analysis method
    try {
      final geminiService = _ref.read(geminiServiceProvider);
      return await geminiService.queryForAnalysis(fullPrompt);
    } catch (e) {
      return 'Eco-Advisor: An error occurred while running the deep data analysis.';
    }
  }
}

final analyticsServiceProvider = Provider<AnalyticsService>((ref) {
  return AnalyticsService(ref);
});
