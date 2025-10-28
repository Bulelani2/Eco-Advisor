// lib/core/local_db/hive_initializer.dart

import 'package:eco_advisor_mobile/models/transaction.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:eco_advisor_mobile/core/constants.dart';

// Import all model adapters (must run build_runner first!)
// import 'package:eco_advisor_mobile/models/product.h.dart'; 
// import 'package:eco_advisor_mobile/models/trader_profile.h.dart'; 

final hiveInitializerProvider = FutureProvider<void>((ref) async {
  final appDocumentDir = await getApplicationDocumentsDirectory();
  await Hive.initFlutter(appDocumentDir.path);
  
  // Register all generated adapters
  // Hive.registerAdapter(TraderProfileAdapter()); 
  // Hive.registerAdapter(ProductAdapter());
  Hive.registerAdapter(TransactionAdapter());
  Hive.registerAdapter(TransactionTypeAdapter()); 
  
  // Open the dedicated boxes
  await Hive.openBox(kSettingsBox);
  // await Hive.openBox<TraderProfile>(kTraderProfileBox);
  // await Hive.openBox<Product>(kProductBox);
  await Hive.openBox<Transaction>(kTransactionBox);
});