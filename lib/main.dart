import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'theme.dart';
import 'models/clothing_item.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/home_screen.dart';
import 'screens/add_item_screen.dart';
import 'screens/edit_item_screen.dart';
import 'screens/details_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyStyleApp());
}

class MyStyleApp extends StatelessWidget {
  const MyStyleApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Wrap the entire app in ChangeNotifierProvider to distribute state reactively
    return ChangeNotifierProvider(
      create: (context) => WardrobeState(),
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
