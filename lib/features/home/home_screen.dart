import 'package:eco_advisor_mobile/services/data/expense_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:eco_advisor_mobile/features/home/home_controller.dart'; 
import 'package:eco_advisor_mobile/services/data/data_sync_service.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(homeControllerProvider);
    final controller = ref.read(homeControllerProvider.notifier);
    final transactionsAsync = ref.watch(dataSyncServiceProvider);
    final expensesAsync = ref.watch(expenseServiceProvider); // <-- ADD THIS LINE
    
    final isListening = state.status == 'Listening...';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Eco Advisor'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          transactionsAsync.when(
            data: (txns) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: (transactionsAsync.isLoading || expensesAsync.isLoading)
                ? const Center(child: Padding(
                    padding: EdgeInsets.all(14.0),
                    child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)),
                  ))
                : Chip(
                    label: Text(
                      '${(transactionsAsync.valueOrNull?.length ?? 0) + (expensesAsync.valueOrNull?.length ?? 0)} Logs', 
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.teal),
                    ),
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
          ),
            loading: () => const Center(child: Text('...')),
            error: (e, s) => const Center(child: Text('Error')),
          ),
        ],
      ),
      body: Column(
        children: [
          // Chat History List
          Expanded(
            child: ListView.builder(
              reverse: true,
              padding: const EdgeInsets.only(top: 10, bottom: 8),
              itemCount: state.messages.length,
              itemBuilder: (context, index) {
                final message = state.messages[state.messages.length - 1 - index];
                final isUser = message.startsWith('You:');
                
                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 10.0),
                    padding: const EdgeInsets.all(12.0),
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                    decoration: BoxDecoration(
                      color: isUser ? Colors.teal.shade100 : Colors.blueGrey.shade50,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(16.0),
                        topRight: const Radius.circular(16.0),
                        bottomLeft: isUser ? const Radius.circular(16.0) : Radius.zero,
                        bottomRight: isUser ? Radius.zero : const Radius.circular(16.0),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 2,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                    child: Text(
                      message,
                      style: TextStyle(
                        fontWeight: isUser ? FontWeight.w500 : FontWeight.normal,
                        color: isUser ? Colors.teal.shade800 : Colors.black87,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          
          // Input/Status Area
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  state.status, 
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isListening ? Colors.redAccent : Colors.teal.shade700
                  )
                ),
                const SizedBox(height: 12),
                // Dynamic Input based on Listening state
                isListening 
                  ? _buildStopRecordingButton(controller, isListening)
                  : _buildManualInput(context, controller),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Widget for the mic button (when idle) or stop button (when listening)
  Widget _buildStopRecordingButton(HomeController controller, bool isListening) {
    return ElevatedButton.icon(
      onPressed: isListening ? controller.stopVoiceInput : controller.startVoiceInput,
      icon: Icon(
        isListening ? Icons.stop : Icons.mic, 
        size: 28
      ),
      label: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12.0),
        child: Text(
          isListening ? 'STOP RECORDING' : 'START TALKING',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: isListening ? Colors.redAccent : Colors.teal,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 5,
      ),
    );
  }

  // Widget for manual text input
  Widget _buildManualInput(BuildContext context, HomeController controller) {
    final textController = TextEditingController();
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: textController,
            decoration: InputDecoration(
              hintText: 'Type your transaction or query...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Colors.grey.shade100,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
            ),
            onSubmitted: (text) {
              controller.processManualInput(text);
              textController.clear();
            },
          ),
        ),
        const SizedBox(width: 8),
        // Send Button
        Container(
          height: 48,
          width: 48,
          decoration: BoxDecoration(
            color: Colors.teal,
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            icon: const Icon(Icons.send, color: Colors.white),
            onPressed: () {
              controller.processManualInput(textController.text);
              textController.clear();
              // Unfocus to hide keyboard
              FocusScope.of(context).unfocus(); 
            },
          ),
        ),
        const SizedBox(width: 8),
        // Voice Button (only visible when not listening)
        Container(
          height: 48,
          width: 48,
          decoration: BoxDecoration(
            color: Colors.teal.shade300,
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            icon: const Icon(Icons.mic_none, color: Colors.white),
            onPressed: controller.startVoiceInput,
          ),
        ),
      ],
    );
  }
}
