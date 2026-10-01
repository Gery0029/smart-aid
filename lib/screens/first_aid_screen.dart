import 'package:flutter/material.dart';

import '../services/ai_service.dart';

class FirstAidScreen extends StatefulWidget {
  const FirstAidScreen({super.key});

  @override
  State<FirstAidScreen> createState() => _FirstAidScreenState();
}

class _FirstAidScreenState extends State<FirstAidScreen> {
  final _controller = TextEditingController();
  String _result = '';
  bool _loading = false;

  final List<Map<String, dynamic>> _quickTopics = [
    {
      'label': 'Burns',
      'icon': Icons.local_fire_department,
      'text': 'Someone got burned by fire or hot water',
    },
    {
      'label': 'Choking',
      'icon': Icons.air,
      'text': 'Someone is choking and cannot breathe',
    },
    {
      'label': 'Cuts / Bleeding',
      'icon': Icons.bloodtype,
      'text': 'Someone has a deep cut that is bleeding heavily',
    },
    {
      'label': 'Fainting',
      'icon': Icons.person_off,
      'text': 'Someone has fainted and is unconscious',
    },
    {
      'label': 'Snake Bite',
      'icon': Icons.pest_control,
      'text': 'Someone was bitten by a snake',
    },
    {
      'label': 'Fracture',
      'icon': Icons.healing,
      'text': 'Someone may have a broken bone',
    },
    {
      'label': 'Poisoning',
      'icon': Icons.warning,
      'text': 'Someone swallowed poison or a harmful substance',
    },
    {
      'label': 'Heart / Chest Pain',
      'icon': Icons.favorite,
      'text': 'Someone has severe chest pain',
    },
  ];

  Future<void> _getFirstAid() async {
    final input = _controller.text.trim();
    if (input.isEmpty) return;

    FocusScope.of(context).unfocus();

    setState(() {
      _loading = true;
      _result = '';
    });

    final res = await AIService.firstAid(input);

    if (!mounted) return;
    setState(() {
      _result = res;
      _loading = false;
    });
  }

  void _useQuickTopic(String text) {
    _controller.text = text;
    _getFirstAid();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('First Aid'),
        backgroundColor: Colors.red.shade100,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Red warning banner
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red, width: 1.5),
              ),
              child: const Row(
                children: [
                  Icon(Icons.warning_amber_rounded, color: Colors.red),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'In a real emergency, call 999 first. This is guidance only.',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Quick topic buttons
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Quick topics:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _quickTopics.map((topic) {
                return ActionChip(
                  avatar: Icon(topic['icon'] as IconData, size: 18),
                  label: Text(topic['label'] as String),
                  onPressed: () => _useQuickTopic(topic['text'] as String),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // Text input
            TextField(
              controller: _controller,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Or describe the emergency in your own words...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            FilledButton.icon(
              onPressed: _loading ? null : _getFirstAid,
              icon: const Icon(Icons.medical_services),
              label: Text(
                _loading ? 'Getting guidance...' : 'Get First Aid Guidance',
              ),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                backgroundColor: Colors.red.shade600,
              ),
            ),

            if (_loading)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              ),

            const SizedBox(height: 12),

            Expanded(
              child: SingleChildScrollView(
                child: SelectableText(
                  _result,
                  style: const TextStyle(fontSize: 15, height: 1.5),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
