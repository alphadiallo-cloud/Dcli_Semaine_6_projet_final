import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io' show Platform;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/edit_screen.dart';
import 'screens/register_screen.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/edit_user_screen.dart';

void main() {
  // Initialize FFI only for desktop platforms
  if (!Platform.isAndroid && !Platform.isIOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  int? _loggedInUserId;

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _loggedInUserId = prefs.getInt('loggedInUserId');
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ToDo List App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueAccent),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
    initialRoute: _loggedInUserId != null ? '/home' : '/login',
    onGenerateRoute: (settings) {
      switch (settings.name) {
        case '/login':
          return MaterialPageRoute(
            builder: (context) => LoginScreen(onLogin: (userId) {
              setState(() => _loggedInUserId = userId);
              SharedPreferences.getInstance().then((prefs) => prefs.setInt('loggedInUserId', userId));
            }),
          );
        case '/register':
          return MaterialPageRoute(
            builder: (context) => RegisterScreen(onRegister: (userId) {
              setState(() => _loggedInUserId = userId);
              SharedPreferences.getInstance().then((prefs) => prefs.setInt('loggedInUserId', userId));
            }),
          );
        case '/home':
          return MaterialPageRoute(
            builder: (context) => HomeScreen(userId: _loggedInUserId!, onLogout: () {
              setState(() => _loggedInUserId = null);
              SharedPreferences.getInstance().then((prefs) => prefs.remove('loggedInUserId'));
            }),
          );
        case '/edit':
          return MaterialPageRoute(
            builder: (context) => EditScreen(userId: _loggedInUserId!),
            settings: settings,
          );
        case '/forgot_password':
          return MaterialPageRoute(
            builder: (context) => const ForgotPasswordScreen(),
          );
        case '/settings':
          return MaterialPageRoute(
            builder: (context) => SettingsScreen(userId: _loggedInUserId!, onLogout: () {
              setState(() => _loggedInUserId = null);
              SharedPreferences.getInstance().then((prefs) => prefs.remove('loggedInUserId'));
            }),
          );
        case '/edit_user':
          return MaterialPageRoute(
            builder: (context) => EditUserScreen(userId: _loggedInUserId!),
          );
        default:
          return null;
      }
    },
    );
  }
}
