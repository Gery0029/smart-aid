import 'package:flutter/material.dart';

import '../services/lock_service.dart';
import '../services/biometric_service.dart';
import '../services/auth_service.dart';
import 'home_screen.dart';
import 'login_screen.dart';

class LockScreen extends StatefulWidget {
  final Future<void> Function(bool) toggleTheme;
  final bool isDark;

  const LockScreen({
    super.key,
    required this.toggleTheme,
    required this.isDark,
  });

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  bool _checking = true;

  @override
  void initState() {
    super.initState();
    // Auto-prompt fingerprint on first render
    WidgetsBinding.instance.addPostFrameCallback((_) => _unlock());
  }

  Future<void> _unlock() async {
    final available = await BiometricService.isAvailable();
    if (!available) {
      // No fingerprint enrolled — log out and go to Login
      await _logoutToLogin();
      return;
    }

    final success = await BiometricService.authenticate();
    if (!mounted) return;

    if (success) {
      final loggedIn = await AuthService.isLoggedIn();
      if (!mounted) return;
      if (loggedIn) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => HomeScreen(
              toggleTheme: widget.toggleTheme,
              isDark: widget.isDark,
            ),
          ),
        );
        return;
      }
      // No session — force login
      await _logoutToLogin();
      return;
    }

    // Fingerprint failed — stay on this screen
    setState(() => _checking = false);
  }

  Future<void> _logoutToLogin() async {
    await AuthService.logout();
    await LockService.disableLock();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) =>
            LoginScreen(toggleTheme: widget.toggleTheme, isDark: widget.isDark),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset('assets/cut_logo.png', height: 100, width: 100),
                const SizedBox(height: 24),
                const Text(
                  'Smart Aid is Locked',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Unlock with your fingerprint to continue',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade600),
                ),
                const SizedBox(height: 48),
                if (_checking)
                  const CircularProgressIndicator()
                else
                  IconButton(
                    onPressed: _unlock,
                    iconSize: 80,
                    icon: const Icon(Icons.fingerprint),
                    color: Theme.of(context).colorScheme.primary,
                  ),
                const SizedBox(height: 24),
                if (!_checking)
                  TextButton(
                    onPressed: _unlock,
                    child: const Text('Try again'),
                  ),
                const SizedBox(height: 32),
                TextButton(
                  onPressed: _logoutToLogin,
                  child: const Text(
                    'Use password instead',
                    style: TextStyle(fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
