// // lib/main.dart
// import 'package:eco_advisor_mobile/firebase_options.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:eco_advisor_mobile/core/local_db/hive_initializer.dart';
// import 'package:eco_advisor_mobile/features/home/home_screen.dart';

// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   // Ensure we wrap the app in ProviderScope for Riverpod
//   await Firebase.initializeApp(
//     options: DefaultFirebaseOptions.currentPlatform,
//   );
//   runApp(const ProviderScope(child: EcoAdvisorApp()));
// }

// class EcoAdvisorApp extends ConsumerWidget {
//   const EcoAdvisorApp({super.key});

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     // Watch the Hive initializer provider
//     final hiveInit = ref.watch(hiveInitializerProvider);

//     return MaterialApp(
//       title: 'Eco Advisor',
//       theme: ThemeData(
//         primarySwatch: Colors.green,
//         useMaterial3: true,
//       ),
//       home: hiveInit.when(
//         // Show loading spinner while Hive is setting up
//         loading: () => const LoadingScreen(),
//         // Show error if setup failed
//         error: (err, stack) => ErrorScreen(error: err),
//         // Once successful, show the main application screen
//         data: (_) => const HomeScreen(),
//       ),
//     );
//   }
// }

// class LoadingScreen extends StatelessWidget {
//   const LoadingScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return const Scaffold(
//       body: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             CircularProgressIndicator(),
//             SizedBox(height: 20),
//             Text('Initializing data services...'),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class ErrorScreen extends StatelessWidget {
//   final Object error;
//   const ErrorScreen({required this.error, super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Error')),
//       body: Center(
//         child: Text('An initialization error occurred: $error'),
//       ),
//     );
//   }
// }


import 'dart:io';

import 'package:eco_advisor_mobile/features/Report/ReportScreen.dart';
import 'package:eco_advisor_mobile/firebase_options.dart';
import 'package:eco_advisor_mobile/models/expense.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart' as path_provider;
import 'package:eco_advisor_mobile/models/transaction.dart';
import 'package:eco_advisor_mobile/features/home/home_screen.dart';

// Global State for managing navigation index
final navigationIndexProvider = StateProvider<int>((ref) => 0);

// Synchronous Hive initialization and cleanup
Future<void> initHiveAndCleanup() async {
  // 1. Get the directory path for Hive storage
  final appDocumentDir = await path_provider.getApplicationDocumentsDirectory();
  final path = Directory('${appDocumentDir.path}/hive_data');

  if (kDebugMode) {
    print('Hive initialization path: ${path.path}');
  }

  try {
    // 2. Initialize Hive in the determined path
    Hive.init(path.path);
    
    // 3. Register all adapters (TransactionAdapter uses TypeId 10)
    Hive.registerAdapter(TransactionAdapter());
    Hive.registerAdapter(TransactionTypeAdapter());
    // NOTE: If you have other models (Product, TraderProfile), register them here too!

  } catch (e) {
    // 4. Handle initialization errors (like the persistent TypeAdapter conflict)
    if (kDebugMode) {
      print('--- HIVE INITIALIZATION ERROR DETECTED ---');
      print('Error: $e');
      print('Attempting to delete the Hive directory at ${path.path} to resolve conflict.');
    }

    // Forcefully delete the entire directory if a conflict is found
    if (await path.exists()) {
      await path.delete(recursive: true);
    }
    
    if (kDebugMode) {
      print('Hive directory deleted. Re-initializing Hive.');
    }

    // 5. Re-initialize Hive now that the old conflicting data is gone
    Hive.init(path.path);
    Hive.registerAdapter(TransactionAdapter());
    Hive.registerAdapter(TransactionTypeAdapter());
    Hive.registerAdapter(ExpenseAdapter()); // <-- ADD THIS LINE (AGAIN)
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Synchronously initialize Hive and perform cleanup before running the app
  await initHiveAndCleanup();
  
  // We can open the boxes here or let the DataSyncService handle it.
  // We'll trust DataSyncService to open the Transaction box.
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const ProviderScope(child: MainAppShell()));
}

class MainAppShell extends ConsumerWidget {
  const MainAppShell({super.key});

  final List<Widget> _screens = const [
    HomeScreen(),
    ReportScreen(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(navigationIndexProvider);
    // Since we initialized Hive in main(), we don't need to watch hiveInitializerProvider here.

    return MaterialApp(
      title: 'Eco Advisor',
      theme: ThemeData(
        primarySwatch: Colors.teal,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        useMaterial3: false, // Explicitly using Material 2 components for familiar UI
      ),
      home: Scaffold(
        body: _screens[currentIndex],
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: currentIndex,
          selectedItemColor: Colors.teal,
          unselectedItemColor: Colors.grey,
          onTap: (index) {
            ref.read(navigationIndexProvider.notifier).state = index;
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.chat_bubble_outline),
              label: 'Chat',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart),
              label: 'Reports',
            ),
          ],
        ),
      ),
    );
  }
}

