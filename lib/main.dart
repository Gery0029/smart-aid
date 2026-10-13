import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'services/auth_service.dart';
import 'screens/lock_screen.dart';
import 'services/lock_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  runApp(const SmartAidApp());
}

class SmartAidApp extends StatefulWidget {
  const SmartAidApp({super.key});

  @override
  State<SmartAidApp> createState() => _SmartAidAppState();
}

class _SmartAidAppState extends State<SmartAidApp> {
  static const _themeKey = 'dark_mode';
  bool _isDark = false;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isDark = prefs.getBool(_themeKey) ?? false;
      _loaded = true;
    });
  }

  Future<void> toggleTheme(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_themeKey, value);
    setState(() => _isDark = value);
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      return const MaterialApp(
        home: Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }

    return MaterialApp(
      title: 'Smart Aid',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0EA5E9)),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0EA5E9),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: _isDark ? ThemeMode.dark : ThemeMode.light,
      home: SmartAidRoot(toggleTheme: toggleTheme, isDark: _isDark),
    );
  }
}

class SmartAidRoot extends StatelessWidget {
  final Future<void> Function(bool) toggleTheme;
  final bool isDark;

  const SmartAidRoot({
    super.key,
    required this.toggleTheme,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<bool>>(
      future: Future.wait([
        AuthService.isLoggedIn(),
        LockService.isLockEnabled(),
      ]),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final loggedIn = snapshot.data?[0] ?? false;
        final lockEnabled = snapshot.data?[1] ?? false;

        // If lock is enabled and user is logged in → show LockScreen
        if (loggedIn && lockEnabled) {
          return LockScreen(toggleTheme: toggleTheme, isDark: isDark);
        }

        // Otherwise → normal flow
        if (loggedIn) {
          return HomeScreen(toggleTheme: toggleTheme, isDark: isDark);
        }
        return LoginScreen(toggleTheme: toggleTheme, isDark: isDark);
      },
    );
  }
}
