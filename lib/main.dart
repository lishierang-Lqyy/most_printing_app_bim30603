import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'services/auth_service.dart';
import 'services/inventory_service.dart';
import 'services/order_service.dart';
import 'services/payment_service.dart';
import 'theme/app_theme.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Graceful Firebase initialization (if google-services.json is present)
  try {
    await Firebase.initializeApp();
    debugPrint('Firebase initialized successfully.');
  } catch (e) {
    debugPrint('Firebase initialization skipped or not configured: $e');
  }

  // Initialize cached services
  await AuthService().init();
  await OrderService().init();
  await PaymentService().init();
  await InventoryService().init();

  runApp(const MostPrintingApp());
}

class MostPrintingApp extends StatelessWidget {
  const MostPrintingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Most Printing Service Management',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const SplashScreen(),
    );
  }
}
