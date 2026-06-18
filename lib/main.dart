import 'package:flutter/material.dart';
import 'theme.dart';
import 'models/clothing_item.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/home_screen.dart';
import 'screens/add_item_screen.dart';
import 'screens/edit_item_screen.dart';
import 'screens/details_screen.dart';

void main() {
  runApp(const MyStyleApp());
}

class MyStyleApp extends StatelessWidget {
  const MyStyleApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Wrap the entire app in WardrobeProvider to distribute state reactively
    return WardrobeProvider(
      notifier: WardrobeState(),
      child: MaterialApp(
        title: 'MyStyle',
        debugShowCheckedModeBanner: false,
        theme: MyStyleTheme.lightTheme,
        initialRoute: '/splash',
        routes: {
          '/splash': (context) => const SplashScreen(),
          '/login': (context) => const LoginScreen(),
          '/signup': (context) => const SignupScreen(),
          '/home': (context) => const HomeScreen(),
          '/add-item': (context) => const AddItemScreen(),
          '/edit-item': (context) => const EditItemScreen(),
          '/details': (context) => const DetailsScreen(),
        },
      ),
    );
  }
}
