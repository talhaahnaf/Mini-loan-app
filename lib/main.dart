import 'package:basic/views/splash_screen.dart';
import 'package:basic/views/login_screen.dart';
import 'package:basic/views/home_screen.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(MiniLoanApp());
}

class MiniLoanApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mini Loan App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: SplashScreen(), // Start with SplashScreen
      routes: {
        '/login': (context) => LoginScreen(),
        '/home': (context) => const HomeScreen(),
      },
    );
  }
}
