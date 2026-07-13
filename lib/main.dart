import 'package:flutter/material.dart';
// ignore: unused_import
import 'screen/homepage.dart';
// ignore: unused_import
import 'auth/login.dart';
// ignore: unused_import
import 'splash_screen.dart';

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
      title: 'Flutter Demo',
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.deepPurple)),
      home: const SplashScreen(),
      routes:{
        '/login': (context) => const LoginScreen(isRegister: false ),
        '/home': (context) => const HomePage(isLoggedIn: true),
      },
    );
  }
}
