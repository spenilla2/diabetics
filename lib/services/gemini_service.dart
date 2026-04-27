import 'dart:io';
import 'dart:typed_data';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:diabetes_app/models/medical_profile.dart';

class GeminiService {
  static const _apiKey = 'AIzaSyAsjLVSkoc9OT2DPImGyb8Y3hJimmKiRDw';  // TODO: Replace with your actual Gemini API key
  late final GenerativeModel _model;

  GeminiService() {
    _model = GenerativeModel(model: 'gemini-1.5-flash', apiKey: _apiKey);
  }

  Future<String> analyzeFoodImage(File imageFile, MedicalProfile? profile) async {
    final Uint8List imageBytes = await imageFile.readAsBytes();
    final imagePart = DataPart('image/jpeg', imageBytes);

    final profileContext = profile != null
        ? '''
Datos del paciente:
- Ratio insulina/carbohidratos: ${profile.insulinCarbRatio} (1U por cada ${profile.insulinCarbRatio}g de carbos)
- Factor de sensibilidad: ${profile.sensitivityFactor} mg/dL por unidad
- Rango objetivo de glucosa: ${profile.targetGlucoseMin}-${profile.targetGlucoseMax} mg/dL
- Insulina rápida: ${profile.fastInsulinType}
- Insulina lenta: ${profile.slowInsulinType}
- Peso: ${profile.weight} kg
- Edad: ${profile.age} años
- Horario insulina lenta: ${profile.slowInsulinSchedule}
'''
        : 'No hay perfil médico configurado. Usa valores estándar.';

    final prompt = TextPart('''
Eres un asistente médico especializado en diabetes. Analiza esta foto de alimentos y responde en español con:

1. **Alimentos identificados**: lista de lo que ves en la imagen
2. **Calorías aproximadas**: total estimado
3. **Carbohidratos estimados**: en gramos
4. **Qué tan beneficioso es**: escala del 1-10 para un diabético y por qué
5. **Insulina rápida recomendada**: unidades basadas en los carbohidratos
6. **Insulina lenta recomendada**: dosis y horario sugerido
7. **Recomendaciones**: consejos breves

$profileContext

IMPORTANTE: Esto es solo orientativo, no reemplaza la consulta médica.
''');

    final response = await _model.generateContent([
      Content.multi([prompt, imagePart]),
    ]);

    return response.text ?? 'No se pudo analizar la imagen.';
  }
}
