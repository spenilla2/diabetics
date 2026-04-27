import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:diabetes_app/services/gemini_service.dart';
import 'package:diabetes_app/services/database_service.dart';

class FoodAnalysisScreen extends StatefulWidget {
  const FoodAnalysisScreen({super.key});

  @override
  State<FoodAnalysisScreen> createState() => _FoodAnalysisScreenState();
}

class _FoodAnalysisScreenState extends State<FoodAnalysisScreen> {
  final _gemini = GeminiService();
  final _db = DatabaseService();
  final _picker = ImagePicker();
  File? _image;
  String? _analysis;
  bool _loading = false;

  Future<void> _captureAndAnalyze(ImageSource source) async {
    final picked = await _picker.pickImage(source: source, imageQuality: 80);
    if (picked == null) return;

    setState(() {
      _image = File(picked.path);
      _loading = true;
      _analysis = null;
    });

    try {
      final profile = await _db.getMedicalProfile();
      final result = await _gemini.analyzeFoodImage(_image!, profile);
      setState(() => _analysis = result);
    } catch (e) {
      setState(() => _analysis = 'Error al analizar: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: _loading ? null : () => _captureAndAnalyze(ImageSource.camera),
                icon: const Icon(Icons.camera_alt),
                label: const Text('Cámara'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _loading ? null : () => _captureAndAnalyze(ImageSource.gallery),
                icon: const Icon(Icons.photo_library),
                label: const Text('Galería'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (_image != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(_image!, height: 200, fit: BoxFit.cover),
          ),
        const SizedBox(height: 16),
        if (_loading) const Center(child: CircularProgressIndicator()),
        if (_analysis != null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SelectableText(_analysis!),
            ),
          ),
      ],
    );
  }
}
