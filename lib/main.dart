import 'package:flutter/material.dart';
import 'package:diagnosa_cabai_1/auth/login.dart';
import 'package:diagnosa_cabai_1/screen/homepage.dart';
import 'package:diagnosa_cabai_1/splash_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  
  
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Pakar Cabai',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const SplashScreen(),
      routes:{
        '/login': (context) => const LoginScreen(isRegister: false ),
        '/home': (context) => const HomePage(isLoggedIn: true),
      },
    );
  }
}
