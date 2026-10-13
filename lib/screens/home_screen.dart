import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import 'login_screen.dart';
import 'symptom_screen.dart';
import 'first_aid_screen.dart';
import 'history_screen.dart';
import 'medication_screen.dart';
import 'emergency_screen.dart';
import 'bmi_screen.dart';
import '../data/health_tips.dart';

class HomeScreen extends StatefulWidget {
  final Future<void> Function(bool) toggleTheme;
  final bool isDark;

  const HomeScreen({
    super.key,
    required this.toggleTheme,
    required this.isDark,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  late final List<Widget> _screens = [
    DashboardTab(
      onNavigate: (i) => setState(() => _index = i),
      toggleTheme: widget.toggleTheme,
      isDark: widget.isDark,
    ),
    const SymptomScreen(),
    const MedicationScreen(),
    const EmergencyScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(
            icon: Icon(Icons.psychology),
            label: 'Symptoms',
          ),
          NavigationDestination(icon: Icon(Icons.medication), label: 'Meds'),
          NavigationDestination(icon: Icon(Icons.emergency), label: 'SOS'),
        ],
      ),
    );
  }
}

class DashboardTab extends StatefulWidget {
  final void Function(int index) onNavigate;
  final Future<void> Function(bool) toggleTheme;
  final bool isDark;

  const DashboardTab({
    super.key,
    required this.onNavigate,
    required this.toggleTheme,
    required this.isDark,
  });

  @override
  State<DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<DashboardTab> {
  String _userName = '';

  @override
  void initState() {
    super.initState();
    _loadName();
  }

  Future<void> _loadName() async {
    final name = await AuthService.getUserName();
    if (mounted) setState(() => _userName = name ?? '');
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You will need to log in again.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    await AuthService.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) =>
            LoginScreen(toggleTheme: widget.toggleTheme, isDark: widget.isDark),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Aid'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        actions: [
          IconButton(
            icon: Icon(widget.isDark ? Icons.light_mode : Icons.dark_mode),
            tooltip: widget.isDark
                ? 'Switch to light mode'
                : 'Switch to dark mode',
            onPressed: () => widget.toggleTheme(!widget.isDark),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Log out',
            onPressed: _logout,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_userName.isNotEmpty) ...[
            Text(
              'Hi $_userName 👋',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'Welcome to Smart Aid for CUT',
              style: TextStyle(
                fontSize: 13,
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
          ],
          _HomeCard(
            icon: Icons.medical_services,
            title: 'First Aid',
            subtitle: 'Get step-by-step emergency guidance',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FirstAidScreen()),
              );
            },
          ),
          _HomeCard(
            icon: Icons.psychology,
            title: 'Symptom Checker',
            subtitle: 'Describe how you feel, get AI guidance',
            onTap: () => widget.onNavigate(1),
          ),
          _HomeCard(
            icon: Icons.medication,
            title: 'Medications',
            subtitle: 'Track and get reminders for your meds',
            onTap: () => widget.onNavigate(2),
          ),
          _HomeCard(
            icon: Icons.history,
            title: 'Medical History',
            subtitle: 'View and manage your past records',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HistoryScreen()),
              );
            },
          ),
          _HomeCard(
            icon: Icons.monitor_weight,
            title: 'BMI Calculator',
            subtitle: 'Check your body mass index',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => BmiScreen()),
              );
            },
          ),
          _HomeCard(
            icon: Icons.emergency,
            title: 'Emergency',
            subtitle: 'Quick access to emergency contacts',
            onTap: () => widget.onNavigate(3),
          ),
          const SizedBox(height: 24),
          Card(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.local_hospital,
                        color: Theme.of(context).colorScheme.primary,
                        size: 28,
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'CUT Health Centre',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Campus Clinic — Chinhoyi University of Technology',
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    '+263 67 2127445',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          // ⬇️ DAILY HEALTH TIP CARD
          Card(
            color: Colors.green.withValues(alpha: 0.15),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.lightbulb,
                        color: Colors.green,
                        size: 24,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Daily Health Tip',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Colors.green.shade800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    HealthTips.getTodayTip()['title']!,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    HealthTips.getTodayTip()['tip']!,
                    style: const TextStyle(fontSize: 13, height: 1.4),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            color: Theme.of(context).colorScheme.errorContainer,
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.info_outline, size: 28),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Smart Aid is a student project for CUT students. It does not replace the CUT Health Centre or professional medical advice.',
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _HomeCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        leading: Icon(
          icon,
          size: 36,
          color: Theme.of(context).colorScheme.primary,
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
