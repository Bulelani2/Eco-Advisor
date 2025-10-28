import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_recognition_error.dart' show SpeechRecognitionError;
import 'package:speech_to_text/speech_to_text.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/foundation.dart'; // Import for kDebugMode

// State tracks the recognized words (String). The state is empty when idle or listening.
class VoiceService extends StateNotifier<String> {
  final SpeechToText _speech;
  
  VoiceService() : _speech = SpeechToText(), super('');

  // Request permissions and initialize the engine
  Future<bool> initialize() async {
    // Check and request permission
    var status = await Permission.microphone.request();

    if (status.isGranted) {
      // ONLY initialize if permission is granted
      final success = await _speech.initialize(
        onStatus: (status) => {
          if (kDebugMode) {
            print('STT Status: $status')
          }
        },
        onError: _onSpeechError, // Now calling the custom handler
        debugLogging: true, // Enable debug logging for better troubleshooting
      );
      if (!success) {
        state = 'Error: Speech engine initialization failed.';
      }
      return success;
    } else if (status.isPermanentlyDenied) {
      openAppSettings();
      state = 'Error: Permission permanently denied. Open settings to enable.';
    } else {
      state = 'Error: Permission denied.';
    }
    return false;
  }
  
  // Start listening to the user's voice
  Future<void> startListening() async {
    if (!_speech.isAvailable) {
      state = 'Error: Speech engine not available.';
      return; 
    }

    if (!_speech.isListening) {
      // Clear state and start listening
      state = 'Listening...'; 
      await _speech.listen(
        onResult: (result) {
          // *** CRITICAL FIX: Always set the recognized words (even interim) in debug,
          // but if it's FINAL, set it and stop immediately.
          
          // 1. Always update state with the latest transcript (interim or final)
          if (result.recognizedWords.isNotEmpty) {
             state = result.recognizedWords;
          } else if (result.finalResult) {
            // Edge case: If final result is empty, we must still set it to propagate the end of listening.
            state = result.recognizedWords;
          }

          // 2. If it's the final result, stop the engine.
          if (result.finalResult) {
            stopListening(); 
          }
        },
        // Maximum time to keep listening
        listenFor: const Duration(seconds: 30),
        // CRITICAL FIX: Increased pauseFor significantly to prevent premature timeouts 
        // when dealing with simulated or quiet microphone input.
        pauseFor: const Duration(seconds: 10),
      );
    }
  }

  // Stop listening and finalize the text (triggered automatically by STT on finalResult)
  void stopListening() {
    if (_speech.isListening) {
      _speech.stop();
    }
  }

  // NEW: Manual stop initiated by the user
  void manualStop() {
    if (_speech.isListening) {
      // 1. Stop the STT engine immediately
      _speech.stop();
      // 2. Clear any interim transcript state to prevent processing (HomeController handles reset to 'Idle')
      state = ''; 
    }
  }

  // NEW: Error handler that stops listening and reports the error
  void _onSpeechError(SpeechRecognitionError error) {
    // Explicitly stop listening to clear the engine state
    if (_speech.isListening) {
      _speech.stop();
    }
    // Update the state with a clear error message for the HomeController
    state = 'Error: Speech not recognized. Please try again.';
    if (kDebugMode) {
      print('STT Error Handler triggered: ${error.errorMsg}');
    }
  }

  /// Resets the transcript state back to an empty string.
  void clearTranscript() {
    state = '';
  }

  bool get isListening => _speech.isListening;
}

final voiceServiceProvider = StateNotifierProvider<VoiceService, String>((ref) {
  return VoiceService();
});

