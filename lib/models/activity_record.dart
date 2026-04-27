class ActivityRecord {
  int? id;
  String activityType;
  int durationMinutes;
  int? heartRate;
  String? notes;
  DateTime recordedAt;

  ActivityRecord({
    this.id,
    required this.activityType,
    required this.durationMinutes,
    this.heartRate,
    this.notes,
    DateTime? recordedAt,
  }) : recordedAt = recordedAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
    'activityType': activityType,
    'durationMinutes': durationMinutes,
    'heartRate': heartRate,
    'notes': notes,
    'recordedAt': recordedAt.toIso8601String(),
  };

  factory ActivityRecord.fromMap(Map<String, dynamic> map) => ActivityRecord(
    id: map['id'] as int?,
    activityType: map['activityType'] ?? '',
    durationMinutes: map['durationMinutes'] ?? 0,
    heartRate: map['heartRate'] as int?,
    notes: map['notes'],
    recordedAt: DateTime.parse(map['recordedAt']),
  );

  String get intensityLevel {
    if (heartRate == null) return 'sin datos';
    if (heartRate! < 100) return 'baja';
    if (heartRate! < 140) return 'media';
    return 'alta';
  }
}
