class GlucoseRecord {
  int? id;
  double glucoseLevel;
  double? carbsGrams;
  double? insulinDose;
  String mealType;
  String? notes;
  DateTime recordedAt;

  GlucoseRecord({
    this.id,
    required this.glucoseLevel,
    this.carbsGrams,
    this.insulinDose,
    this.mealType = 'fasting',
    this.notes,
    DateTime? recordedAt,
  }) : recordedAt = recordedAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
    'glucoseLevel': glucoseLevel,
    'carbsGrams': carbsGrams,
    'insulinDose': insulinDose,
    'mealType': mealType,
    'notes': notes,
    'recordedAt': recordedAt.toIso8601String(),
  };

  factory GlucoseRecord.fromMap(Map<String, dynamic> map) => GlucoseRecord(
    id: map['id'] as int?,
    glucoseLevel: (map['glucoseLevel'] as num).toDouble(),
    carbsGrams: (map['carbsGrams'] as num?)?.toDouble(),
    insulinDose: (map['insulinDose'] as num?)?.toDouble(),
    mealType: map['mealType'] ?? 'fasting',
    notes: map['notes'],
    recordedAt: DateTime.parse(map['recordedAt']),
  );

  String get glucoseStatus {
    if (glucoseLevel < 70) return 'low';
    if (glucoseLevel <= 130) return 'normal';
    if (glucoseLevel <= 180) return 'high';
    return 'very_high';
  }
}
