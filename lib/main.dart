import 'package:flutter/material.dart';
import 'pages/home_page.dart';
import 'pages/login_page.dart';
import 'pages/register_page.dart';
import 'pages/user_page.dart';
import 'pages/public_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  static final ValueNotifier<bool> isLoggedIn = ValueNotifier<bool>(false);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Color Palette App',
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginPage(),
        '/home': (context) => const HomePage(title: 'All Colors'),
        '/register': (context) => const RegisterPage(),
        '/user': (context) => const UserPage(),
        '/public': (context) => const PublicPage(),
      },
    );
  }
}