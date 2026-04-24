import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'providers/card_provider.dart';
import 'screens/wallet_dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // Enable Firestore offline persistence
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );

  runApp(
    ChangeNotifierProvider(
      create: (_) => CardProvider(),
      child: const BizWalletApp(),
    ),
  );
}

class BizWalletApp extends StatelessWidget {
  const BizWalletApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Glacier — Biz Wallet',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Inter',
        scaffoldBackgroundColor: const Color(0xFF0A0E1A),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF7DD3FC),
          secondary: Color(0xFF88B4CC),
          tertiary: Color(0xFFC8A0F0),
          surface: Color(0xFF0F1524),
          error: Color(0xFFFF6B6B),
          onPrimary: Color(0xFF001F2E),
          onSurface: Color(0xFFE0E8F0),
          onError: Color(0xFF1A0000),
        ),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: Color(0xFFE0E8F0), fontFamily: 'Inter'),
          bodySmall: TextStyle(color: Color(0xFFA0B4C4), fontFamily: 'Inter'),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0x990F1524),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0x0DFFFFFF)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0x4D7DD3FC)),
          ),
        ),
        snackBarTheme: const SnackBarThemeData(
          backgroundColor: Color(0xFF1A2438),
          contentTextStyle: TextStyle(color: Color(0xFFE0E8F0), fontFamily: 'Inter'),
        ),
      ),
      home: const WalletDashboardScreen(),
    );
  }
}

