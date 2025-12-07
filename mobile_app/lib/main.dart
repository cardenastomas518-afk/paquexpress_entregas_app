import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/login_screen.dart';
import 'screens/package_list_screen.dart';

void main() {
  runApp(const PaquexpressApp());
}

class PaquexpressApp extends StatefulWidget {
  const PaquexpressApp({super.key});

  @override
  State<PaquexpressApp> createState() => _PaquexpressAppState();
}

class _PaquexpressAppState extends State<PaquexpressApp> {
  bool _checkingSession = true;
  int? _userId;

  @override
  void initState() {
    super.initState();
    _loadSession();
  }

  Future<void> _loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userId = prefs.getInt('user_id');
      _checkingSession = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_checkingSession) {
      return const MaterialApp(
        home: Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Paquexpress OSM',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Color(0xFF4361EE)),
        useMaterial3: true,
      ),
      home: _userId == null
          ? const LoginScreen()
          : PackageListScreen(userId: _userId!),
    );
  }
}
