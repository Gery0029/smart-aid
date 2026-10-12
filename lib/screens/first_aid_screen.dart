import 'package:flutter/material.dart';

import '../services/ai_service.dart';
import '../services/auth_service.dart';

class FirstAidScreen extends StatefulWidget {
  const FirstAidScreen({super.key});

  @override
  State<FirstAidScreen> createState() => _FirstAidScreenState();
}

class _FirstAidScreenState extends State<FirstAidScreen> {
  final _controller = TextEditingController();
  String _result = '';
  String? _activeImage; // path of the image to show for the current result
  bool _loading = false;

  final List<Map<String, dynamic>> _quickTopics = [
    {
      'label': 'Burns',
      'icon': Icons.local_fire_department,
      'text': 'Someone got burned by fire or hot water',
      'image': 'assets/first_aid/burns.png',
    },
    {
      'label': 'Choking',
      'icon': Icons.air,
      'text': 'Someone is choking and cannot breathe',
      'image': 'assets/first_aid/choking.png',
    },
    {
      'label': 'Cuts / Bleeding',
      'icon': Icons.bloodtype,
      'text': 'Someone has a deep cut that is bleeding heavily',
      'image': 'assets/first_aid/cuts.png',
    },
    {
      'label': 'Fainting',
      'icon': Icons.person_off,
      'text': 'Someone has fainted and is unconscious',
      'image': 'assets/first_aid/fainting.png',
    },
    {
      'label': 'Snake Bite',
      'icon': Icons.pest_control,
      'text': 'Someone was bitten by a snake',
      'image': 'assets/first_aid/snake_bite.png',
    },
    {
      'label': 'Fracture',
      'icon': Icons.healing,
      'text': 'Someone may have a broken bone',
      'image': 'assets/first_aid/fracture.png',
    },
    {
      'label': 'Poisoning',
      'icon': Icons.warning,
      'text': 'Someone swallowed poison or a harmful substance',
      'image': 'assets/first_aid/poisoning.png',
    },
    {
      'label': 'Heart / Chest Pain',
      'icon': Icons.favorite,
      'text': 'Someone has severe chest pain',
      'image': 'assets/first_aid/heart.png',
    },
  ];

  // Map keywords in the user's text to image paths — used when typing freely
  String? _detectImageFromText(String text) {
    final lower = text.toLowerCase();
    for (final topic in _quickTopics) {
      final label = (topic['label'] as String).toLowerCase();
      if (lower.contains(label.split(' ').first)) {
        return topic['image'] as String;
      }
    }
    if (lower.contains('burn')) return 'assets/first_aid/burns.png';
    if (lower.contains('chok')) return 'assets/first_aid/choking.png';
    if (lower.contains('cut') || lower.contains('bleed')) {
      return 'assets/first_aid/cuts.png';
    }
    if (lower.contains('faint') || lower.contains('unconscious')) {
      return 'assets/first_aid/fainting.png';
    }
    if (lower.contains('snake') || lower.contains('bite')) {
      return 'assets/first_aid/snake_bite.png';
    }
    if (lower.contains('fracture') || lower.contains('broken')) {
      return 'assets/first_aid/fracture.png';
    }
    if (lower.contains('poison') || lower.contains('swallow')) {
      return 'assets/first_aid/poisoning.png';
    }
    if (lower.contains('heart') || lower.contains('chest')) {
      return 'assets/first_aid/heart.png';
    }
    return null;
  }

  Future<void> _getFirstAid({String? imagePath}) async {
    final input = _controller.text.trim();
    if (input.isEmpty) return;

    FocusScope.of(context).unfocus();

    // Figure out which image to eventually show
    final detected = imagePath ?? _detectImageFromText(input);

    setState(() {
      _loading = true;
      _result = '';
      _activeImage = null;
    });

    final res = await AIService.firstAid(input);
    // Log activity
    await AuthService.logActivity(
      action: 'First Aid',
      details:
          'Queried: "${input.length > 60 ? '${input.substring(0, 60)}...' : input}"',
    );

    if (!mounted) return;
    setState(() {
      _result = res;
      _activeImage = detected;
      _loading = false;
    });
  }

  void _useQuickTopic(String text, String imagePath) {
    _controller.text = text;
    _getFirstAid(imagePath: imagePath);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: const Text('First Aid'),
        backgroundColor: Colors.red.shade100,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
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
                        'In a real emergency, call 994 first. This is guidance only.',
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

              // Quick topics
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
                    onPressed: () => _useQuickTopic(
                      topic['text'] as String,
                      topic['image'] as String,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              // Text input
              TextField(
                controller: _controller,
                maxLines: 3,
                textInputAction: TextInputAction.newline,
                decoration: const InputDecoration(
                  hintText: 'Or describe the emergency in your own words...',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),

              FilledButton.icon(
                onPressed: _loading ? null : () => _getFirstAid(),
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

              // ILLUSTRATION — shows above the AI text
              if (_activeImage != null && _result.isNotEmpty) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    _activeImage!,
                    height: 220,
                    width: double.infinity,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      // Gracefully handle a missing image
                      return Container(
                        height: 100,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.image_not_supported,
                            size: 40,
                            color: Colors.grey,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // AI TEXT RESULT
              if (_result.isNotEmpty)
                SelectableText(
                  _result,
                  style: const TextStyle(fontSize: 15, height: 1.5),
                ),
            ],
          ),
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
