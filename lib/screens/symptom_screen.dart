import 'package:flutter/material.dart';

import '../services/ai_service.dart';

import '../services/auth_service.dart';

class SymptomScreen extends StatefulWidget {
  const SymptomScreen({super.key});

  @override
  State<SymptomScreen> createState() => _SymptomScreenState();
}

class _SymptomScreenState extends State<SymptomScreen> {
  final _controller = TextEditingController();
  String _result = '';
  bool _loading = false;

  Future<void> _check() async {
    final input = _controller.text.trim();
    if (input.isEmpty) return;

    FocusScope.of(context).unfocus(); // hide keyboard

    setState(() {
      _loading = true;
      _result = '';
    });

    final res = await AIService.checkSymptoms(input);
    // Log activity
    await AuthService.logActivity(
      action: 'Symptom Check',
      details:
          'Checked: "${input.length > 60 ? '${input.substring(0, 60)}...' : input}"',
    );

    if (!mounted) return;
    setState(() {
      _result = res;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Symptom Checker'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _controller,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: 'Describe your symptoms...\ne.g. "headache and fever for 2 days"',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _loading ? null : _check,
              icon: const Icon(Icons.search),
              label: Text(_loading ? 'Analyzing...' : 'Check Symptoms'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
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
