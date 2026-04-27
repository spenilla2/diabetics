import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:diabetes_app/models/glucose_record.dart';
import 'package:diabetes_app/services/database_service.dart';

class GlucoseScreen extends StatefulWidget {
  const GlucoseScreen({super.key});

  @override
  State<GlucoseScreen> createState() => _GlucoseScreenState();
}

class _GlucoseScreenState extends State<GlucoseScreen> {
  final _db = DatabaseService();
  List<GlucoseRecord> _records = [];

  @override
  void initState() {
    super.initState();
    _loadRecords();
  }

  Future<void> _loadRecords() async {
    final records = await _db.getGlucoseRecords();
    setState(() => _records = records);
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'low': return Colors.orange;
      case 'normal': return Colors.green;
      case 'high': return Colors.amber;
      default: return Colors.red;
    }
  }

  Future<void> _addRecord() async {
    final result = await showDialog<GlucoseRecord>(
      context: context,
      builder: (_) => const AddGlucoseDialog(),
    );
    if (result != null) {
      await _db.insertGlucoseRecord(result);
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
            if (_records.length >= 2) _buildChart(),
            const SizedBox(height: 16),
            if (_records.isEmpty)
              const Center(child: Padding(
                padding: EdgeInsets.all(32),
                child: Text('Sin registros de glucosa'),
              )),
            ..._records.map((r) => Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: _statusColor(r.glucoseStatus),
                  child: Text('${r.glucoseLevel.toInt()}', style: const TextStyle(color: Colors.white, fontSize: 12)),
                ),
                title: Text('${r.glucoseLevel} mg/dL - ${r.mealType}'),
                subtitle: Text(DateFormat('dd/MM/yyyy HH:mm').format(r.recordedAt)),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline, size: 20),
                  onPressed: () async {
                    await _db.deleteGlucoseRecord(r.id!);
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

  Widget _buildChart() {
    final chartRecords = _records.reversed.toList();
    return SizedBox(
      height: 200,
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: true),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 40)),
            bottomTitles: AxisTitles(sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              getTitlesWidget: (value, meta) {
                final i = value.toInt();
                if (i < 0 || i >= chartRecords.length) return const SizedBox();
                return Text(DateFormat('dd/MM').format(chartRecords[i].recordedAt), style: const TextStyle(fontSize: 10));
              },
            )),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: chartRecords.asMap().entries.map((e) =>
                FlSpot(e.key.toDouble(), e.value.glucoseLevel),
              ).toList(),
              isCurved: true,
              color: Colors.red,
              dotData: const FlDotData(show: true),
              belowBarData: BarAreaData(show: true, color: Colors.red.withValues(alpha: 0.1)),
            ),
          ],
          extraLinesData: ExtraLinesData(horizontalLines: [
            HorizontalLine(y: 70, color: Colors.orange, strokeWidth: 1, dashArray: [5, 5]),
            HorizontalLine(y: 130, color: Colors.orange, strokeWidth: 1, dashArray: [5, 5]),
          ]),
        ),
      ),
    );
  }
}

class AddGlucoseDialog extends StatefulWidget {
  const AddGlucoseDialog({super.key});

  @override
  State<AddGlucoseDialog> createState() => _AddGlucoseDialogState();
}

class _AddGlucoseDialogState extends State<AddGlucoseDialog> {
  final _glucoseCtrl = TextEditingController();
  final _carbsCtrl = TextEditingController();
  final _insulinCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _mealType = 'fasting';

  final _mealTypes = {
    'fasting': 'Ayunas',
    'breakfast': 'Desayuno',
    'lunch': 'Almuerzo',
    'dinner': 'Cena',
    'snack': 'Snack',
  };

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Registrar glucometría'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _glucoseCtrl,
              decoration: const InputDecoration(labelText: 'Glucosa (mg/dL)*'),
              keyboardType: TextInputType.number,
            ),
            DropdownButtonFormField<String>(
              value: _mealType,
              items: _mealTypes.entries.map((e) =>
                DropdownMenuItem(value: e.key, child: Text(e.value)),
              ).toList(),
              onChanged: (v) => setState(() => _mealType = v!),
              decoration: const InputDecoration(labelText: 'Momento'),
            ),
            TextField(
              controller: _carbsCtrl,
              decoration: const InputDecoration(labelText: 'Carbohidratos (g)'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: _insulinCtrl,
              decoration: const InputDecoration(labelText: 'Insulina aplicada (U)'),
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
            final glucose = double.tryParse(_glucoseCtrl.text);
            if (glucose == null) return;
            Navigator.pop(context, GlucoseRecord(
              glucoseLevel: glucose,
              mealType: _mealType,
              carbsGrams: double.tryParse(_carbsCtrl.text),
              insulinDose: double.tryParse(_insulinCtrl.text),
              notes: _notesCtrl.text.isEmpty ? null : _notesCtrl.text,
            ));
          },
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}
