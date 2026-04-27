import 'package:flutter/material.dart';
import 'package:diabetes_app/models/medical_profile.dart';
import 'package:diabetes_app/services/database_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _db = DatabaseService();
  final _formKey = GlobalKey<FormState>();
  late MedicalProfile _profile;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final profile = await _db.getMedicalProfile();
    setState(() {
      _profile = profile ?? MedicalProfile();
      _loading = false;
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();
    await _db.saveMedicalProfile(_profile);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Perfil guardado')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Datos personales', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          _numField('Edad', _profile.age.toDouble(), (v) => _profile.age = v.toInt()),
          _numField('Peso (kg)', _profile.weight, (v) => _profile.weight = v),
          const SizedBox(height: 16),
          Text('Configuración de insulina', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          _numField('Ratio insulina/carbohidratos (1U por Xg)', _profile.insulinCarbRatio, (v) => _profile.insulinCarbRatio = v),
          _numField('Factor de sensibilidad (mg/dL por U)', _profile.sensitivityFactor, (v) => _profile.sensitivityFactor = v),
          _numField('Glucosa objetivo mín (mg/dL)', _profile.targetGlucoseMin, (v) => _profile.targetGlucoseMin = v),
          _numField('Glucosa objetivo máx (mg/dL)', _profile.targetGlucoseMax, (v) => _profile.targetGlucoseMax = v),
          _textField('Tipo insulina rápida', _profile.fastInsulinType, (v) => _profile.fastInsulinType = v),
          _textField('Tipo insulina lenta', _profile.slowInsulinType, (v) => _profile.slowInsulinType = v),
          _textField('Horario insulina lenta', _profile.slowInsulinSchedule, (v) => _profile.slowInsulinSchedule = v),
          const SizedBox(height: 24),
          FilledButton(onPressed: _save, child: const Text('Guardar perfil')),
        ],
      ),
    );
  }

  Widget _numField(String label, double value, ValueChanged<double> onSaved) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TextFormField(
        initialValue: value == 0 ? '' : value.toString(),
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
        keyboardType: TextInputType.number,
        onSaved: (v) => onSaved(double.tryParse(v ?? '') ?? 0),
      ),
    );
  }

  Widget _textField(String label, String value, ValueChanged<String> onSaved) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TextFormField(
        initialValue: value,
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
        onSaved: (v) => onSaved(v ?? ''),
      ),
    );
  }
}
