import 'package:flutter/material.dart';

import '../data/database_helper.dart';
import '../services/notification_service.dart';

class MedicationScreen extends StatefulWidget {
  const MedicationScreen({super.key});

  @override
  State<MedicationScreen> createState() => _MedicationScreenState();
}

class _MedicationScreenState extends State<MedicationScreen> {
  List<Medication> _meds = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final meds = await DatabaseHelper.instance.getAllMedications();
    if (!mounted) return;
    setState(() {
      _meds = meds;
      _loading = false;
    });
  }

  Future<void> _addMedication() async {
    final nameCtrl = TextEditingController();
    final doseCtrl = TextEditingController();
    TimeOfDay time = TimeOfDay.now();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSt) => AlertDialog(
          title: const Text('Add Medication'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Medication name'),
              ),
              TextField(
                controller: doseCtrl,
                decoration: const InputDecoration(
                  labelText: 'Dosage (e.g. 500mg)',
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('Time: '),
                  TextButton(
                    onPressed: () async {
                      final picked = await showTimePicker(
                        context: ctx,
                        initialTime: time,
                      );
                      if (picked != null) setSt(() => time = picked);
                    },
                    child: Text(time.format(ctx)),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    if (ok != true) return;
    if (nameCtrl.text.trim().isEmpty) return;

    final med = Medication(
      name: nameCtrl.text.trim(),
      dosage: doseCtrl.text.trim().isEmpty ? 'dose' : doseCtrl.text.trim(),
      hour: time.hour,
      minute: time.minute,
    );

    final id = await DatabaseHelper.instance.insertMedication(med);

    await NotificationService.scheduleDaily(
      id: id,
      medName: med.name,
      dosage: med.dosage,
      hour: med.hour,
      minute: med.minute,
    );

    _load();
  }

  Future<void> _delete(Medication med) async {
    if (med.id == null) return;
    await NotificationService.cancel(med.id!);
    await DatabaseHelper.instance.deleteMedication(med.id!);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Medications'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        actions: [
          IconButton(
            icon: const Icon(Icons.alarm),
            tooltip: 'Grant alarm permission',
            onPressed: () async {
              final result =
                  await NotificationService.requestExactAlarmPermission();
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Alarm permission: $result')),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.notifications_active),
            tooltip: 'Show immediate notification',
            onPressed: () {
              NotificationService.showNow();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Firing immediate notification')),
              );
            },
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _meds.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No medications yet.\nTap + to add one.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ListView.builder(
              itemCount: _meds.length,
              itemBuilder: (ctx, i) {
                final m = _meds[i];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: ListTile(
                    leading: const Icon(Icons.medication, size: 36),
                    title: Text(m.name),
                    subtitle: Text('${m.dosage} • ${m.timeFormatted}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _delete(m),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addMedication,
        child: const Icon(Icons.add),
      ),
    );
  }
}
