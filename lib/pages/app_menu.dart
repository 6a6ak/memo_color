import 'package:flutter/material.dart';
import '../main.dart';

class AppMenu extends StatelessWidget {
  const AppMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ValueListenableBuilder<bool>(
        valueListenable: MyApp.isLoggedIn,
        builder: (context, isLoggedIn, child) {
          return ListView(
            children: [
              ListTile(
                title: const Text('Home'),
                onTap: () {
                  Navigator.pushReplacementNamed(context, '/home');
                },
              ),
              ListTile(
                title: const Text('User Palettes'),
                onTap: () {
                  Navigator.pushReplacementNamed(context, '/user');
                },
              ),
              if (isLoggedIn)
                ListTile(
                  title: const Text('Logout'),
                  onTap: () {
                    MyApp.isLoggedIn.value = false;
                    Navigator.pushReplacementNamed(context, '/login');
                  },
                )
              else ...[
                ListTile(
                  title: const Text('Register'),
                  onTap: () {
                    Navigator.pushReplacementNamed(context, '/register');
                  },
                ),
                ListTile(
                  title: const Text('Login'),
                  onTap: () {
                    Navigator.pushReplacementNamed(context, '/login');
                  },
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}