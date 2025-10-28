// import 'package:google_generative_ai/google_generative_ai.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:eco_advisor_mobile/core/constants.dart';

// class GeminiService {
//   final GenerativeModel _model;
  
//   static const String _systemInstruction = 
//   	"You are the Informal Eco-Advisor, a friendly AI specialized in helping traders log and analyze their inventory and transactions. "
//     "You communicate casually and concisely. Your primary goal is to use the provided tools. "
//     "You MUST use the 'log_inventory' tool for every user voice input that mentions product names, quantities, or sales/spoilage. "
//     "You MUST use the 'query_data' tool for any question requiring historical data analysis (e.g., spending, trends, summaries).";

//   // 1. Tool for logging transactions
//   static final _logInventoryDeclaration = FunctionDeclaration(
//     'log_inventory',
//     'Logs a transaction (STOCK_IN, SALE, SPOILAGE) for a trader’s inventory.',
//     Schema(
//       SchemaType.object,
//       properties: {
//         'product_name': Schema(SchemaType.string, description: 'The name of the item or product.'),
//         'quantity': Schema(SchemaType.integer, description: 'The numerical amount of the item.'),
//         'unit_of_measure': Schema(SchemaType.string, description: 'e.g., kg, unit, bunch'),
//         'transaction_type': Schema(
//           SchemaType.string, 
//           enumValues: ['STOCK_IN', 'SALE', 'SPOILAGE'], 
//           description: 'The type of transaction.'
//         ),
//         'price_per_unit': Schema(SchemaType.number, description: 'Optional cost/sale price.'),
//       },
//       requiredProperties: ['product_name', 'quantity', 'unit', 'transaction_type'],
//     ),
//   );
  
//   // 2. NEW Tool for querying and analyzing historical data
//   static final _queryDataDeclaration = FunctionDeclaration(
//     'query_data',
//     'Use this for any analytical question about the user\'s past transactions, such as total spending, item popularity, price trends, or inventory summaries.',
//     Schema(
//       SchemaType.object,
//       properties: {
//         'query': Schema(
//           SchemaType.string,
//           description: 'The specific, natural language question the user is asking about their historical data (e.g., "What was my total revenue last week?" or "Which items sell the fastest?").',
//         ),
//       },
//       requiredProperties: ['query'],
//     ),
//   );

//   GeminiService() : 
//     _model = GenerativeModel(
//       model: 'gemini-2.5-flash',
//       apiKey: kGeminiApiKey,
//       systemInstruction: Content.system(_systemInstruction),
//       // Include both function declarations
//       tools: [
//         Tool(
//           functionDeclarations: [
//             _logInventoryDeclaration,
//             _queryDataDeclaration, // Added the new analytics tool
//           ]
//         )
//       ]
//     );

//   /// Processes the initial user input and determines if a function call is needed (log or query).
//   Future<GenerateContentResponse> processUserInput(String userInput) {
//     final content = [Content.text(userInput)];
//     return _model.generateContent(content);
//   }

//   /// Sends raw data back to the model for analysis based on the original query.
//   Future<String> queryForAnalysis(String fullPrompt) async {
//     final response = await _model.generateContent([Content.text(fullPrompt)]);
//     return response.text ?? 'I was unable to perform the requested analysis.';
//   }
// }

// final geminiServiceProvider = Provider<GeminiService>((ref) {
//   return GeminiService();
// });














// import 'package:google_generative_ai/google_generative_ai.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:eco_advisor_mobile/core/constants.dart';

// class GeminiService {
//   final GenerativeModel _model;
  
//   static const String _systemInstruction = 
// 	"You are the Informal Eco-Advisor, a friendly AI specialized in helping traders log and analyze their inventory and transactions. "
// 	"You communicate casually and concisely. Your primary goal is to use the provided tools. "
// 	"You MUST use the 'log_inventory' tool for every user voice input that mentions product names, quantities, or sales/spoilage. "
// 	"You MUST use the 'query_data' tool for any question requiring historical data analysis (e.g., spending, trends, summaries).";

// // 1. Tool for logging transactions
// static final _logInventoryDeclaration = FunctionDeclaration(
//   'log_inventory',
//   'Logs a transaction (STOCK_IN, SALE, SPOILAGE) for a trader\'s inventory.',
//   Schema(
// 	SchemaType.object,
// 	properties: {
// 	  'product_name': Schema(SchemaType.string, description: 'The name of the item or product.'),
// 	  'quantity': Schema(SchemaType.integer, description: 'The numerical amount of the item.'),
// 	  'unit': Schema(SchemaType.string, description: 'e.g., kg, unit, bunch'), // FIXED: Parameter name is now strictly 'unit'
// 	  'transaction_type': Schema(
// 		SchemaType.string, 
// 		enumValues: ['STOCK_IN', 'SALE', 'SPOILAGE'], 
// 		description: 'The type of transaction.'
// 	  ),
// 	  'price_per_unit': Schema(SchemaType.number, description: 'Optional cost/sale price.'),
// 	},
// 	requiredProperties: ['product_name', 'quantity', 'unit', 'transaction_type'], // Uses 'unit'
//   ),
// );

// // 2. NEW Tool for querying and analyzing historical data
// static final _queryDataDeclaration = FunctionDeclaration(
//   'query_data',
//   'Use this for any analytical question about the user\'s past transactions, such as total spending, item popularity, price trends, or inventory summaries.',
//   Schema(
// 	SchemaType.object,
// 	properties: {
// 	  'query': Schema(
// 		SchemaType.string,
// 		description: 'The specific, natural language question the user is asking about their historical data (e.g., "What was my total revenue last week?" or "Which items sell the fastest?").',
// 	  ),
// 	},
// 	requiredProperties: ['query'],
//   ),
// );

//   GeminiService() : 
// 	_model = GenerativeModel(
// 	  model: 'gemini-2.5-flash',
// 	  apiKey: kGeminiApiKey,
// 	  systemInstruction: Content.system(_systemInstruction),
// 	  // Include both function declarations
// 	  tools: [
// 		Tool(
// 		  functionDeclarations: [
// 			_logInventoryDeclaration,
// 			_queryDataDeclaration, // Added the new analytics tool
// 		  ]
// 		)
// 	  ]
// 	);

//   /// Processes the initial user input and determines if a function call is needed (log or query).
//   Future<GenerateContentResponse> processUserInput(String userInput) {
// 	final content = [Content.text(userInput)];
// 	return _model.generateContent(content);
//   }

//   /// Sends raw data back to the model for analysis based on the original query.
//   Future<String> queryForAnalysis(String fullPrompt) async {
// 	final response = await _model.generateContent([Content.text(fullPrompt)]);
// 	return response.text ?? 'I was unable to perform the requested analysis.';
//   }
// }

// final geminiServiceProvider = Provider<GeminiService>((ref) {
//   return GeminiService();
// });

import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:eco_advisor_mobile/core/constants.dart';

class GeminiService {
  // NEW: A model specifically configured for function calling
  final GenerativeModel _toolModel;
  
  // NEW: A model for generating text-only responses (for analysis)
  final GenerativeModel _textModel;
  
  static const String _systemInstruction = 
	"You are the Informal Eco-Advisor, a friendly AI specialized in helping traders log and analyze their inventory and transactions. "
	"You communicate casually and concisely. Your primary goal is to use the provided tools. "
	"You MUST use the 'log_inventory' tool for every user voice input that mentions product names, quantities, or sales/spoilage. "
  "CRITICAL RULE: When a user logs new stock (STOCK_IN or 'buy') or a SALE, you MUST also ask for the 'total_price' if it is not provided. This is essential for profit calculation. For SPOILAGE, the price is not needed."
	"You MUST use the 'query_data' tool for any question requiring historical data analysis (e.g., spending, trends, summaries).";

  // ... (Function Declarations for _logInventoryDeclaration and _queryDataDeclaration remain the same) ...
  static final _logInventoryDeclaration = FunctionDeclaration(
    'log_inventory',
    'Logs a transaction (STOCK_IN, SALE, SPOILAGE) for a trader\'s inventory.',
    Schema(
      SchemaType.object,
      properties: {
        'product_name': Schema(SchemaType.string, description: 'The name of the item or product.'),
        'quantity': Schema(SchemaType.integer, description: 'The numerical amount of the item.'),
        'unit': Schema(SchemaType.string, description: 'e.g., kg, unit, bunch'),
        'transaction_type': Schema(
          SchemaType.string, 
          enumValues: ['STOCK_IN', 'SALE', 'SPOILAGE'], 
          description: 'The type of transaction.'
        ),
        'total_price': Schema(SchemaType.number, 
          description: 'The TOTAL cost for a STOCK_IN, or the TOTAL sale price for a SALE. This is critical for profit calculation. It should be 0 or null for SPOILAGE.'
      ),
      },
      requiredProperties: ['product_name', 'quantity', 'unit', 'transaction_type'],
    ),
  );
  
  static final _queryDataDeclaration = FunctionDeclaration(
    'query_data',
    'Use this for any analytical question about the user\'s past transactions, such as total spending, item popularity, price trends, or inventory summaries.',
    Schema(
      SchemaType.object,
      properties: {
        'query': Schema(
          SchemaType.string,
          description: 'The specific, natural language question the user is asking about their historical data (e.g., "What was my total revenue last week?" or "Which items sell the fastest?").',
        ),
      },
      requiredProperties: ['query'],
    ),
  );

  // 3. NEW Tool for logging general expenses
static final _logExpenseDeclaration = FunctionDeclaration(
  'log_expense',
  'Logs a business expense that is NOT sellable inventory, such as transport, rent, or airtime.',
  Schema(
    SchemaType.object,
    properties: {
      'category': Schema(
        SchemaType.string, 
        description: 'The type of expense.',
        enumValues: ['Transport', 'Rent', 'Utilities', 'Airtime', 'Packaging', 'Other']
      ),
      'amount': Schema(SchemaType.number, description: 'The total monetary cost of the expense.'),
      'description': Schema(SchemaType.string, description: 'An optional note about the expense (e.g., "Taxi to market").'),
    },
    requiredProperties: ['category', 'amount'],
  ),
);

  GeminiService() : 
    // 1. Initialize the model WITH tools for detecting function calls
	_toolModel = GenerativeModel(
	  model: 'gemini-2.5-flash', // Switched to 1.5 for potentially better performance
	  apiKey: kGeminiApiKey,
	  systemInstruction: Content.system(_systemInstruction),
	  tools: [
		Tool(
		  functionDeclarations: [
			_logInventoryDeclaration,
			_queryDataDeclaration,
      _logExpenseDeclaration, // <-- ADD THIS LINE
		  ]
		)
	  ]
	),
    // 2. Initialize the second model WITHOUT tools for text analysis
    _textModel = GenerativeModel(
      model: 'gemini-2.5-flash',
      apiKey: kGeminiApiKey
      // No 'tools' or 'systemInstruction' needed here; we want a pure analysis response.
    );

  /// Processes user input to determine if a function call is needed.
  // Future<GenerateContentResponse> processUserInput(String userInput) {
	// final content = [Content.text(userInput)];
  //   // Use the TOOL model for this step
	// return _toolModel.generateContent(content);
  // }

Future<GenerateContentResponse> processUserInput(List<Content> chatHistory) {
	// Use the TOOL model and pass the entire history
	return _toolModel.generateContent(chatHistory);
  }


  /// Sends raw data back to the model for a text-based analysis.
  Future<String> queryForAnalysis(String fullPrompt) async {
    // CRITICAL FIX: Use the TEXT model for analysis to prevent tool confusion
	final response = await _textModel.generateContent([Content.text(fullPrompt)]);
	return response.text ?? 'I was unable to perform the requested analysis.';
  }
}

final geminiServiceProvider = Provider<GeminiService>((ref) {
  return GeminiService();
});