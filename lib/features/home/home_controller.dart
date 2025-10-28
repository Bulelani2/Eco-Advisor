// // lib/features/home/home_controller.dart

// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:eco_advisor_mobile/services/voice/voice_service.dart';
// import 'package:eco_advisor_mobile/services/ai/gemini_service.dart';
// import 'package:eco_advisor_mobile/services/data/data_sync_service.dart';

// // The state represents the chat message history and current status
// class ChatState {
//   final List<String> messages; // Simple list for display
//   final String status; // e.g., 'Listening...', 'Thinking...', 'Idle'

//   ChatState({required this.messages, required this.status});

//   ChatState copyWith({List<String>? messages, String? status}) {
//     return ChatState(
//       messages: messages ?? this.messages,
//       status: status ?? this.status,
//     );
//   }
// }

// class HomeController extends StateNotifier<ChatState> {
//   final Ref _ref;

//   // Placeholder for the currently authenticated user ID
//   // In a real app, this would come from a user/auth provider
//   final String _currentTraderId = 'user-trader-123'; 

//   HomeController(this._ref) : super(ChatState(messages: [], status: 'Idle'));

//   void startVoiceInput() async {
//     final voiceService = _ref.read(voiceServiceProvider.notifier);
    
//     if (await voiceService.initialize()) {
//       voiceService.startListening();
//       state = state.copyWith(status: 'Listening...');
//     } else {
//       state = state.copyWith(status: 'Error: Microphone permission denied.');
//     }
//   }

//   // Called when the VoiceService detects a final result
//   void processVoiceInput(String transcript) async {
//     if (transcript.isEmpty) {
//       state = state.copyWith(status: 'Idle');
//       return;
//     }
    
//     // 1. Update UI with user input
//     final newMessages = [...state.messages, 'You: $transcript'];
//     state = state.copyWith(messages: newMessages, status: 'Thinking...');

//     try {
//       final geminiService = _ref.read(geminiServiceProvider);
//       final response = await geminiService.processUserInput(transcript);

//       if (response.functionCalls.isNotEmpty) {
//         // 2. AI returned a function call -> Log data
//         final call = response.functionCalls.first;
//         final args = call.args;

//         if (call.name == 'log_inventory') {
//           await _ref.read(dataSyncServiceProvider.notifier).logTransactionFromFunctionCall(
//             functionArgs: args,
//             traderId: _currentTraderId,
//           );
          
//           // Respond to the user confirming the action
//           state = state.copyWith(
//             messages: [...newMessages, 'Eco-Advisor: Logged transaction successfully!'],
//             status: 'Idle',
//           );
//         } else {
//           // Handle unknown function
//           _respondWithText('Eco-Advisor: I found an action, but it was an unrecognized command.');
//         }

//       } else {
//         // 3. AI returned a text response -> Display advice
//         final text = response.text ?? "I'm sorry, I couldn't process that.";
//         _respondWithText('Eco-Advisor: $text');
//       }

//     } catch (e) {
//       print('Gemini Processing Error: $e');
//       _respondWithText('Eco-Advisor: An error occurred while contacting the advisor.');
//     }
//   }

//   void _respondWithText(String response) {
//     state = state.copyWith(
//       messages: [...state.messages, response],
//       status: 'Idle',
//     );
//   }
// }

// final homeControllerProvider = StateNotifierProvider.autoDispose<HomeController, ChatState>((ref) {
//   final controller = HomeController(ref);

//   // Watch the voice service for a finalized transcript
//   ref.listen<String>(voiceServiceProvider, (previous, next) {
//     if (previous != 'Listening...' && previous != next && next != 'Listening...' && next.isNotEmpty) {
//       controller.processVoiceInput(next);
//     }
//   });

//   return controller;
// });

// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:eco_advisor_mobile/services/voice/voice_service.dart';
// import 'package:eco_advisor_mobile/services/ai/gemini_service.dart';
// import 'package:eco_advisor_mobile/services/data/data_sync_service.dart';
// import 'package:flutter/foundation.dart'; // Added for kDebugMode logging

// // The state represents the chat message history and current status
// class ChatState {
//   final List<String> messages; // Simple list for display
//   final String status; // e.g., 'Listening...', 'Thinking...', 'Idle'

//   ChatState({required this.messages, required this.status});

//   ChatState copyWith({List<String>? messages, String? status}) {
//     return ChatState(
//       messages: messages ?? this.messages,
//       status: status ?? this.status,
//     );
//   }
// }

// class HomeController extends StateNotifier<ChatState> {
//   final Ref _ref;

//   // Placeholder for the currently authenticated user ID
//   final String _currentTraderId = 'user-trader-123'; 

//   HomeController(this._ref) : super(ChatState(messages: [], status: 'Idle'));

//   void startVoiceInput() async {
//     final voiceService = _ref.read(voiceServiceProvider.notifier);
    
//     if (await voiceService.initialize()) {
//       voiceService.startListening();
//       state = state.copyWith(status: 'Listening...');
//     } else {
//       // Read the detailed error message from VoiceService state
//       final statusMessage = _ref.read(voiceServiceProvider);
//       state = state.copyWith(status: statusMessage);
//     }
//   }

//   // FIX: Added the missing method to manually stop recording (used by the UI)
//   void stopVoiceInput() {
//     final voiceService = _ref.read(voiceServiceProvider.notifier);
//     if (voiceService.isListening) {
//       voiceService.manualStop();
//       // Since manualStop clears the state, we manually reset the status here.
//       // This is the CRITICAL line that makes the button switch back to 'Idle'.
//       state = state.copyWith(status: 'Idle'); 
//     }
//   }
//   // FIX: Added the missing method for processing text input (used by the UI)
//   void processManualInput(String text) {
//     if (text.trim().isNotEmpty) {
//       // Re-use the core logic for AI processing and logging
//       processVoiceInput(text.trim());
//     }
//   }

//   // Called when the VoiceService detects a final result OR manually called via processManualInput
//   void processVoiceInput(String transcript) async {
//     // Note: For voice input, the listener handles clearTranscript, but we still need 
//     // to read and clear it if the transcript came from a listener with an error.

//     if (transcript.isEmpty) {
//       state = state.copyWith(status: 'Idle');
//       return;
//     }
    
//     // 1. Update UI with user input
//     final newMessages = [...state.messages, 'You: $transcript'];
//     state = state.copyWith(messages: newMessages, status: 'Thinking...');

//     try {
//       final geminiService = _ref.read(geminiServiceProvider);
//       final response = await geminiService.processUserInput(transcript);

//       if (response.functionCalls.isNotEmpty) {
//         // 2. AI returned a function call -> Log data
//         final call = response.functionCalls.first;
//         final args = call.args;

//         if (call.name == 'log_inventory') {
//           await _ref.read(dataSyncServiceProvider.notifier).logTransactionFromFunctionCall(
//             functionArgs: args,
//             traderId: _currentTraderId,
//           );
          
//           // Use safer extraction and interpolation for confirmation message
//           final productName = args['product_name'] ?? 'N/A';
//           final quantity = args['quantity'] ?? 'N/A';
//           final unit = args['unit'] ?? 'N/A';
//           final price = args['price_per_unit'] ?? 'N/A';
          
//           _respondWithText(
//             'Eco-Advisor: Logged transaction successfully! '
//             'Details: Item: $productName, Quantity: $quantity $unit, Price: $price.'
//           );
          
//         } else {
//           _respondWithText('Eco-Advisor: I found an action, but it was an unrecognized command: ${call.name}');
//         }

//       } else {
//         // 3. AI returned a text response -> Display advice
//         final text = response.text ?? "I'm sorry, I couldn't process that.";
//         _respondWithText('Eco-Advisor: $text');
//       }

//     } catch (e) {
//       if (kDebugMode) {
//         print('Gemini Processing Error: $e');
//       }
//       _respondWithText('Eco-Advisor: An error occurred while contacting the advisor.');
//     }
//   }

//   void _respondWithText(String response) {
//     state = state.copyWith(
//       messages: [...state.messages, response],
//       status: 'Idle',
//     );
//   }
// }

// final homeControllerProvider = StateNotifierProvider.autoDispose<HomeController, ChatState>((ref) {
//   final controller = HomeController(ref);
//   // Get the notifier instance outside the listener for stable reference
//   final voiceServiceNotifier = ref.read(voiceServiceProvider.notifier);

//   // Watch the voice service for status changes and final transcripts
//   ref.listen<String>(voiceServiceProvider, (previous, next) {
    
//     // Skip interim updates and the 'Listening...' indicator
//     if (next == 'Listening...' || next == previous) return;
    
//     final isErrorMessage = next.startsWith('Error:');
    
//     // FIX: The STT engine has stopped listening. This is the only check we need 
//     // to know that a final result (text, empty string, or error) has occurred.
//     final isFinalResult = !voiceServiceNotifier.isListening;
    
//     if (isFinalResult) {
//       if (isErrorMessage) {
//         // 1. If it's an error (like permission denied or STT error_no_match)
//         controller.state = controller.state.copyWith(status: next);
//       } else {
//         // 2. If it's a final transcript (can be empty string for silent input or full text).
//         // processVoiceInput handles the empty string by resetting to 'Idle'.
//         controller.processVoiceInput(next);
//       }
//       // Always clear the voice service state to prepare for the next input
//       voiceServiceNotifier.clearTranscript(); 
//     }
//   });

//   return controller;
// });

// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:eco_advisor_mobile/services/voice/voice_service.dart';
// import 'package:eco_advisor_mobile/services/ai/gemini_service.dart';
// import 'package:eco_advisor_mobile/services/data/data_sync_service.dart';
// import 'package:eco_advisor_mobile/services/analytics/analytics_service.dart'; // Import NEW Analytics Service
// import 'package:flutter/foundation.dart'; 

// // ... (ChatState remains the same)

// class ChatState {
//   final List<String> messages; // Simple list for display
//   final String status; // e.g., 'Listening...', 'Thinking...', 'Idle'

//   ChatState({required this.messages, required this.status});

//   ChatState copyWith({List<String>? messages, String? status}) {
//     return ChatState(
//       messages: messages ?? this.messages,
//       status: status ?? this.status,
//     );
//   }
// }

// class HomeController extends StateNotifier<ChatState> {
//   final Ref _ref;

//   // Placeholder for the currently authenticated user ID
//   final String _currentTraderId = 'user-trader-123'; 

//   HomeController(this._ref) : super(ChatState(messages: [], status: 'Idle'));

//   void startVoiceInput() async {
//     final voiceService = _ref.read(voiceServiceProvider.notifier);
    
//     if (await voiceService.initialize()) {
//       voiceService.startListening();
//       state = state.copyWith(status: 'Listening...');
//     } else {
//       final statusMessage = _ref.read(voiceServiceProvider);
//       state = state.copyWith(status: statusMessage);
//     }
//   }

//   void stopVoiceInput() {
//     final voiceService = _ref.read(voiceServiceProvider.notifier);
//     if (voiceService.isListening) {
//       voiceService.manualStop();
//       state = state.copyWith(status: 'Idle'); 
//     }
//   }

//   void processManualInput(String text) {
//     if (text.trim().isNotEmpty) {
//       processVoiceInput(text.trim());
//     }
//   }

//   void processVoiceInput(String transcript) async {
//     if (transcript.isEmpty || transcript.startsWith('Error:')) {
//       state = state.copyWith(status: 'Idle');
//       return;
//     }
    
//     // 1. Update UI with user input
//     final newMessages = [...state.messages, 'You: $transcript'];
//     state = state.copyWith(messages: newMessages, status: 'Thinking...');

//     try {
//       final geminiService = _ref.read(geminiServiceProvider);
//       final response = await geminiService.processUserInput(transcript);

//       if (response.functionCalls.isNotEmpty) {
//         // 2. AI returned a function call -> Log data or Query data
//         final call = response.functionCalls.first;
//         final args = call.args;
//         String responseText;

//         if (call.name == 'log_inventory') {
//           // --- Logic for logging transaction (Updated to new schema) ---
//           await _ref.read(dataSyncServiceProvider.notifier).logTransactionFromFunctionCall(
//             functionArgs: args,
//             traderId: _currentTraderId,
//           );
          
//           final productName = args['product_name'] ?? 'N/A';
//           final quantity = args['quantity'] ?? 'N/A';
//           // Use new key unit_of_measure
//           final unit = args['unit_of_measure'] ?? 'N/A';
//           final type = args['transaction_type'] ?? 'N/A';
//           final price = args['price_per_unit'] ?? 'N/A';
          
//           responseText = 
//             'Eco-Advisor: Logged $type transaction successfully! '
//             'Details: Item: $productName, Quantity: $quantity $unit, Price: $price.';

//         } else if (call.name == 'query_data') {
//           // --- NEW Logic: Data Query/Analysis ---
//           final query = args['query'] as String?;

//           if (query != null && query.isNotEmpty) {
//              final analyticsService = _ref.read(analyticsServiceProvider);
//              responseText = await analyticsService.getAnalysisResponse(query);
//           } else {
//              responseText = 'Eco-Advisor: I recognized a data query, but the question was not clear. Please try again.';
//           }

//         } else {
//           responseText = 'Eco-Advisor: I found an action, but it was an unrecognized command: ${call.name}';
//         }
        
//         _respondWithText(responseText);

//       } else {
//         // 3. AI returned a text response -> Display advice (default fallback)
//         final text = response.text ?? "I'm sorry, I couldn't process that.";
//         _respondWithText('Eco-Advisor: $text');
//       }

//     } catch (e) {
//       if (kDebugMode) {
//         print('Gemini Processing Error: $e');
//       }
//       _respondWithText('Eco-Advisor: An error occurred while contacting the advisor.');
//     }
//   }

//   void _respondWithText(String response) {
//     state = state.copyWith(
//       messages: [...state.messages, response],
//       status: 'Idle',
//     );
//   }
// }

// final homeControllerProvider = StateNotifierProvider.autoDispose<HomeController, ChatState>((ref) {
//   final controller = HomeController(ref);
//   final voiceServiceNotifier = ref.read(voiceServiceProvider.notifier);

//   ref.listen<String>(voiceServiceProvider, (previous, next) {
    
//     if (next == 'Listening...' || next == previous) return;
    
//     final isErrorMessage = next.startsWith('Error:');
//     final isFinalResult = !voiceServiceNotifier.isListening;
    
//     if (isFinalResult) {
//       if (isErrorMessage) {
//         controller.state = controller.state.copyWith(status: next);
//       } else {
//         controller.processVoiceInput(next);
//       }
//       voiceServiceNotifier.clearTranscript(); 
//     }
//   });

//   return controller;
// });

import 'package:eco_advisor_mobile/services/data/expense_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:eco_advisor_mobile/services/voice/voice_service.dart';
import 'package:eco_advisor_mobile/services/ai/gemini_service.dart';
import 'package:eco_advisor_mobile/services/data/data_sync_service.dart';
import 'package:eco_advisor_mobile/services/analytics/analytics_service.dart'; 
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter/foundation.dart';
import 'dart:convert';

// The state represents the chat message history and current status
class ChatState {
  final List<String> messages; // Simple list for display
  final String status; // e.g., 'Listening...', 'Thinking...', 'Idle'

  ChatState({required this.messages, required this.status});

  ChatState copyWith({List<String>? messages, String? status}) {
    return ChatState(
      messages: messages ?? this.messages,
      status: status ?? this.status,
    );
  }
}

class HomeController extends StateNotifier<ChatState> {
  final Ref _ref;

  // Placeholder for the currently authenticated user ID
  final String _currentTraderId = 'user-trader-123'; 

  HomeController(this._ref) : super(ChatState(messages: [], status: 'Idle'));

  void startVoiceInput() async {
    final voiceService = _ref.read(voiceServiceProvider.notifier);
    final isInitialized = await voiceService.initialize();

    if (isInitialized) {
      voiceService.startListening();
      state = state.copyWith(status: 'Listening...');
    } else {
      _respondWithText('Eco-Advisor: Could not start voice recognition. Check microphone permissions.');
    }
  }

  void stopVoiceInput() {
    _ref.read(voiceServiceProvider.notifier).manualStop();
    state = state.copyWith(status: 'Idle');
  }

  // // Called by home_screen.dart when the user types and sends a message
  // void processManualInput(String text) async {
  //   if (text.trim().isEmpty) return;

  //   // 1. Display user message
  //   state = state.copyWith(
  //     messages: [...state.messages, 'User: $text'],
  //     status: 'Thinking...',
  //   );

  // Called by home_screen.dart when the user types and sends a message
  void processManualInput(String text) async {
    if (text.trim().isEmpty) return;

    // 1. Display user message (This is an optimistic update)
    final newMessages = [...state.messages, 'User: $text'];
    state = state.copyWith(
      messages: newMessages,
      status: 'Thinking...',
    );

  //   // 2. Call Gemini
  //   try {
  //     final response = await _ref.read(geminiServiceProvider).processUserInput(text);
  //     await _processGeminiResponse(response);
  //   } catch (e) {
  //     if (kDebugMode) {
  //       print('Manual Input Gemini Error: $e');
  //     }
  //     _respondWithText('Eco-Advisor: An error occurred while contacting the advisor. Check your network or API key.');
  //   }
  // }

  // 2. NEW: Build the complete chat history
    final history = _buildHistory(newMessages);

    // 3. Call Gemini with the history
    try {
      final response = await _ref.read(geminiServiceProvider).processUserInput(history);
      await _processGeminiResponse(response);
    } catch (e) {
      if (kDebugMode) {
        print('Manual Input Gemini Error: $e');
      }
      _respondWithText('Eco-Advisor: An error occurred while contacting the advisor. Check your network or API key.');
    }
  }

  /// Handles the Gemini response, checking for function calls first.
  Future<void> _processGeminiResponse(GenerateContentResponse response) async {
    try {
      final candidate = response.candidates?.firstOrNull;
      final part = candidate?.content.parts.firstOrNull;
      
      // --- HARDENED FUNCTION CALL EXTRACTION ---
      // 1. Get the raw map from the Part object's toJson() method.
      final Map<String, dynamic>? partJson = (part?.toJson() as Map<String, dynamic>?);
      
      // 2. Extract the functionCall map directly.
      final functionCallJson = partJson?['functionCall'] as Map<String, dynamic>?;

      String? functionName;
      Map<String, dynamic>? functionArgs;

      if (functionCallJson != null) {
        // 3. Manually extract name and arguments, bypassing FunctionCall class constructors.
        functionName = functionCallJson['name'] as String?;
        functionArgs = functionCallJson['args'] as Map<String, dynamic>?;
      }
      // --- END HARDENED EXTRACTION ---

      if (functionName != null && functionArgs != null) {
        
        if (functionName == 'log_inventory' && functionArgs.isNotEmpty) {
          // 2a. Log Inventory Function Call
          await _ref.read(dataSyncServiceProvider.notifier).logTransactionFromFunctionCall(
            functionArgs: functionArgs,
            traderId: _currentTraderId,
          );

          // // Get response details for chat confirmation
          // final productName = functionArgs['product_name'] ?? 'item';
          // final quantity = functionArgs['quantity'] ?? '0';
          // final unit = functionArgs['unit_of_measure'] ?? 'units';
          
          // _respondWithText('Eco-Advisor: Transaction logged: $quantity $unit of $productName. Your inventory is updated locally.');
         // -----------------------------------------------------------------------------------------------------------------------------------------
          // ... inside _processGeminiResponse method, inside the 'log_inventory' block ...
          // Get response details for chat confirmation
          final productName = functionArgs['product_name'] ?? 'item';
          final quantity = functionArgs['quantity'] ?? '0';
          // FIX: Changed lookup key from 'unit_of_measure' to 'unit'
          final unit = functionArgs['unit'] ?? 'units';
          
          _respondWithText('Eco-Advisor: Transaction logged: $quantity $unit of $productName. Your inventory is updated locally.');
// ... rest of the method

        } else if (functionName == 'log_expense' && functionArgs.isNotEmpty) {
          // --- NEW: Logic for logging an expense ---
          await _ref.read(expenseServiceProvider.notifier).logExpenseFromFunctionCall(
            functionArgs: functionArgs,
            traderId: _currentTraderId,
          );

          // Get response details for chat confirmation
          final category = functionArgs['category'] ?? 'Expense';
          final amount = functionArgs['amount'] ?? '0';
          
          _respondWithText('Eco-Advisor: Got it. Logged an expense of $amount for $category.');

        }
        
         else if (functionName == 'query_data' && functionArgs.isNotEmpty) {
          // 2b. Query Data Function Call (Analytics Step 1)
          final userQuery = functionArgs['query'] as String;
          
          _respondWithText('Eco-Advisor: Running deep analysis on your data...');
          
          // Analytics Step 2: Fetch data and send to the *second* Gemini call
          final analysisResult = await _ref.read(analyticsServiceProvider).getAnalysisResponse(userQuery);
          
          _respondWithText(analysisResult);
        } else {
          // Unrecognized function call
          _respondWithText('Eco-Advisor: I found an action, but it was an unrecognized command: $functionName');
        }

      } else {
        // 3. AI returned a text response -> Display advice (default fallback)
        final text = response.text ?? "I'm sorry, I couldn't process that.";
        _respondWithText('Eco-Advisor: $text');
      }

    } catch (e) {
      if (kDebugMode) {
        // Log the error
        print('Gemini Processing Error (Final Catch): $e');
      }
      _respondWithText('Eco-Advisor: An error occurred while contacting the advisor.');
    }
  }

  void _respondWithText(String response) {
    state = state.copyWith(
      messages: [...state.messages, response],
      status: 'Idle',
    );
  }

  // --- NEW HELPER METHOD ---
  /// Converts the app's message list into a Gemini-compatible List<Content>
  List<Content> _buildHistory(List<String> messages) {
    final history = <Content>[];
    for (final message in messages) {
      if (message.startsWith('User: ')) {
        // Add user message
        history.add(Content.text(message.substring(6))); // Remove "User: "
      } else if (message.startsWith('Eco-Advisor: ')) {
        // Add model message
        history.add(Content.model([TextPart(message.substring(13))])); // Remove "Eco-Advisor: "
      }
    }
    return history;
  }
  
}



final homeControllerProvider = StateNotifierProvider.autoDispose<HomeController, ChatState>((ref) {
  final controller = HomeController(ref);
  final voiceServiceNotifier = ref.read(voiceServiceProvider.notifier);

  ref.listen<String>(voiceServiceProvider, (previous, next) {
    
    // Ignore updates if the transcript hasn't changed or is just the initial state
    if (next == 'Listening...' || next == previous || next.isEmpty) return;
    
    final isErrorMessage = next.startsWith('Error:');
    final isFinalResult = !voiceServiceNotifier.isListening;
    
    if (isFinalResult) {
      if (isErrorMessage) {
        controller.state = controller.state.copyWith(status: 'Idle');
        controller._respondWithText('Eco-Advisor: $next');
      } else if (next.isNotEmpty) {
        // Process the final, non-error transcript
        controller.processManualInput(next);
      }
      // Reset the voice service state after processing or error
      voiceServiceNotifier.clearTranscript();
      controller.state = controller.state.copyWith(status: 'Idle');
    } else {
      // It's an interim result while listening
      // We could update the UI with the interim text, but for now we just show status
      controller.state = controller.state.copyWith(status: 'Listening... (Heard: "$next")');
    }
  });

  return controller;
});
