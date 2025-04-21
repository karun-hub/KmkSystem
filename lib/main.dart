import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'Pages/HomePage.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
      // options: FirebaseOptions(
      //   apiKey: 'AIzaSyB4t7rbBsNQCQh_yqWRaWUIOIRJgXLTxaQ',
      //   appId: '1:662269034084:android:99ecfe532a2cc96568e971',
      //   messagingSenderId: '1:662269034084:android:99ecfe532a2cc96568e971',
      //   projectId: 'kmksystems-e987b',
      //   storageBucket: 'kmksystems-e987b.appspot.com',
      // )
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KMK Systems',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blueGrey,
        primaryColor: Color(0xFF1E2A3B), // Deep navy
        colorScheme: ColorScheme.fromSeed(
          seedColor: Color(0xFF1E2A3B),
          primary: Color(0xFF1E2A3B),
          secondary: Color(0xFFBFA181), // Elegant gold accent
          surface: Colors.white,
          background: Color(0xFFF5F6F8), // Light gray background
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: Color(0xFF1E2A3B),
          elevation: 2,
          centerTitle: true,
          iconTheme: IconThemeData(color: Colors.white),
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.2,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Color(0xFF1E2A3B),
            foregroundColor: Colors.white,
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Color(0xFFE0E0E0)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Color(0xFFE0E0E0)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Color(0xFF1E2A3B), width: 2),
          ),
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          labelStyle: TextStyle(color: Color(0xFF1E2A3B)),
        ),
        cardTheme: CardTheme(
          elevation: 3,
          shadowColor: Colors.black26,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
      ),
      home: const MyHomePage(),
    );
  }
}
