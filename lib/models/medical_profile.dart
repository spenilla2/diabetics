class MedicalProfile {
  int? id;
  double insulinCarbRatio;
  double sensitivityFactor;
  double targetGlucoseMin;
  double targetGlucoseMax;
  String fastInsulinType;
  String slowInsulinType;
  double weight;
  int age;
  String slowInsulinSchedule;

  MedicalProfile({
    this.id,
    this.insulinCarbRatio = 10.0,
    this.sensitivityFactor = 50.0,
    this.targetGlucoseMin = 70.0,
    this.targetGlucoseMax = 130.0,
    this.fastInsulinType = '',
    this.slowInsulinType = '',
    this.weight = 0.0,
    this.age = 0,
    this.slowInsulinSchedule = '',
  });

  Map<String, dynamic> toMap() => {
    'insulinCarbRatio': insulinCarbRatio,
    'sensitivityFactor': sensitivityFactor,
    'targetGlucoseMin': targetGlucoseMin,
    'targetGlucoseMax': targetGlucoseMax,
    'fastInsulinType': fastInsulinType,
    'slowInsulinType': slowInsulinType,
    'weight': weight,
    'age': age,
    'slowInsulinSchedule': slowInsulinSchedule,
  };

  factory MedicalProfile.fromMap(Map<String, dynamic> map) => MedicalProfile(
    id: map['id'] as int?,
    insulinCarbRatio: (map['insulinCarbRatio'] as num? ?? 10.0).toDouble(),
    sensitivityFactor: (map['sensitivityFactor'] as num? ?? 50.0).toDouble(),
    targetGlucoseMin: (map['targetGlucoseMin'] as num? ?? 70.0).toDouble(),
    targetGlucoseMax: (map['targetGlucoseMax'] as num? ?? 130.0).toDouble(),
    fastInsulinType: map['fastInsulinType'] ?? '',
    slowInsulinType: map['slowInsulinType'] ?? '',
    weight: (map['weight'] as num? ?? 0.0).toDouble(),
    age: map['age'] ?? 0,
    slowInsulinSchedule: map['slowInsulinSchedule'] ?? '',
  );
}
