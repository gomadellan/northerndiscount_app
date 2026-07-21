import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'config/app_config.dart';
import 'firebase_options.dart';
import 'screens/home_screen.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await NotificationService.initialize();
  runApp(const NorthernDiscountApp());
}

class NorthernDiscountApp extends StatelessWidget {
  const NorthernDiscountApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Northern Discount',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(AppConfig.colorTeal),
          primary: const Color(AppConfig.colorDark),
          secondary: const Color(AppConfig.colorTeal),
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
