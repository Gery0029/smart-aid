import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class EmergencyScreen extends StatelessWidget {
  const EmergencyScreen({super.key});

  Future<void> _call(BuildContext context, String number, String label) async {
    final uri = Uri.parse('tel:$number');
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text('Cannot dial $number')));
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final contacts = [
      _Contact('Ambulance', '994', Icons.local_hospital, Colors.red),
      _Contact('Police', '995', Icons.local_police, Colors.blue),
      _Contact('Fire', '993', Icons.local_fire_department, Colors.orange),
      _Contact('Poison Control', '999', Icons.science, Colors.green),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.red.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.red, width: 2),
            ),
            child: const Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: Colors.red, size: 32),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'If this is a life-threatening emergency, call emergency services immediately.',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          ...contacts.map(
            (c) => _ContactTile(
              contact: c,
              onTap: () => _call(context, c.number, c.label),
            ),
          ),
        ],
      ),
    );
  }
}

class _Contact {
  final String label;
  final String number;
  final IconData icon;
  final Color color;
  _Contact(this.label, this.number, this.icon, this.color);
}

class _ContactTile extends StatelessWidget {
  final _Contact contact;
  final VoidCallback onTap;

  const _ContactTile({required this.contact, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: contact.color.withValues(alpha: 0.15),
          child: Icon(contact.icon, color: contact.color),
        ),
        title: Text(
          contact.label,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(contact.number),
        trailing: const Icon(Icons.phone, color: Colors.green),
      ),
    );
  }
}
