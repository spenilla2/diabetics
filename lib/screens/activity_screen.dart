import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:diabetes_app/models/activity_record.dart';
import 'package:diabetes_app/services/database_service.dart';

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key});

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  final _db = DatabaseService();
  List<ActivityRecord> _records = [];

  @override
  void initState() {
    super.initState();
    _loadRecords();
  }

  Future<void> _loadRecords() async {
    final records = await _db.getActivityRecords();
    setState(() => _records = records);
  }

  Color _intensityColor(String level) {
    switch (level) {
      case 'baja': return Colors.green;
      case 'media': return Colors.orange;
      case 'alta': return Colors.red;
      default: return Colors.grey;
    }
  }

  Future<void> _addRecord() async {
    final result = await showDialog<ActivityRecord>(
      context: context,
      builder: (_) => const AddActivityDialog(),
    );
    if (result != null) {
      await _db.insertActivityRecord(result);
      _loadRecords();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _loadRecords,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_records.isEmpty)
              const Center(child: Padding(
                padding: EdgeInsets.all(32),
                child: Text('Sin registros de actividad'),
              )),
            ..._records.map((r) => Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: _intensityColor(r.intensityLevel),
                  child: const Icon(Icons.fitness_center, color: Colors.white, size: 20),
                ),
                title: Text('${r.activityType} - ${r.durationMinutes} min'),
                subtitle: Text(
                  '${r.heartRate != null ? "FC: ${r.heartRate} bpm (${r.intensityLevel})" : "Sin FC"}\n'
                  '${DateFormat("dd/MM/yyyy HH:mm").format(r.recordedAt)}',
                ),
                isThreeLine: true,
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline, size: 20),
                  onPressed: () async {
                    await _db.deleteActivityRecord(r.id!);
                    _loadRecords();
                  },
                ),
              ),
            )),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addRecord,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class AddActivityDialog extends StatefulWidget {
  const AddActivityDialog({super.key});

  @override
  State<AddActivityDialog> createState() => _AddActivityDialogState();
}

class _AddActivityDialogState extends State<AddActivityDialog> {
  final _typeCtrl = TextEditingController();
  final _durationCtrl = TextEditingController();
  final _heartRateCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Registrar actividad'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _typeCtrl,
              decoration: const InputDecoration(labelText: 'Tipo de actividad*'),
            ),
            TextField(
              controller: _durationCtrl,
              decoration: const InputDecoration(labelText: 'Duración (minutos)*'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: _heartRateCtrl,
              decoration: const InputDecoration(labelText: 'Ritmo cardíaco (bpm)', helperText: '<100 baja | 100-140 media | >140 alta'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: _notesCtrl,
              decoration: const InputDecoration(labelText: 'Notas'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        FilledButton(
          onPressed: () {
            final type = _typeCtrl.text.trim();
            final duration = int.tryParse(_durationCtrl.text);
            if (type.isEmpty || duration == null) return;
            Navigator.pop(context, ActivityRecord(
              activityType: type,
              durationMinutes: duration,
              heartRate: int.tryParse(_heartRateCtrl.text),
              notes: _notesCtrl.text.isEmpty ? null : _notesCtrl.text,
            ));
          },
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}
