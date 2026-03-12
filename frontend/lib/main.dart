import 'package:flutter/material.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/home_layout.dart';
import 'screens/edit_profile_screen.dart';
import 'screens/home_screen.dart';
import 'screens/bookmarks_screen.dart';
import 'screens/explore_screen.dart'; // added
import 'screens/notifications_screen.dart';
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {

    return MaterialApp(
      debugShowCheckedModeBanner: false,

      initialRoute: "/login",
      home: HomeScreen(),
      routes: {
        "/login": (context) => const LoginScreen(),
        "/signup": (context) => const SignupScreen(),
        "/home": (context) => const HomeLayout(),
        "/editProfile": (context) => const EditProfileScreen(),
        "/bookmarks": (context) => const BookmarksScreen(),
"/notifications": (context) => NotificationsScreen(userId: ""),
        "/explore": (context) => const ExploreScreen(), // added

      },
    );
  }
}