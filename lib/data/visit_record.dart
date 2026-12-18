import 'dart:convert';

import '../engine/risk_engine.dart';

class VisitRecord {
  const VisitRecord({
    required this.id,
    required this.reference,
    required this.date,
    required this.tier,
    required this.symptoms,
    required this.measurements,
    required this.summary,
  });

  final String id;
  final String reference;
  final DateTime date;
  final Tier tier;
  final List<String> symptoms;
  final String measurements;
  final String summary;

  Map<String, Object?> toDatabaseRow() => {
        'id': id,
        'patient_reference': reference,
        'assessed_at': date.millisecondsSinceEpoch,
        'tier': tier.name,
        'symptoms_json': jsonEncode(symptoms),
        'measurements': measurements,
        'summary': summary,
      };

  Map<String, Object?> toJson() => {
        'id': id,
        'reference': reference,
        'date': date.millisecondsSinceEpoch,
        'tier': tier.name,
        'symptoms': symptoms,
        'measurements': measurements,
        'summary': summary,
      };

  factory VisitRecord.fromJson(Map<String, dynamic> json) {
    final tierName = json['tier'] as String? ?? 'unknown';
    return VisitRecord(
      id: json['id'] as String,
      reference: json['reference'] as String,
      date: DateTime.fromMillisecondsSinceEpoch(json['date'] as int),
      tier: Tier.values.firstWhere((value) => value.name == tierName,
          orElse: () => Tier.unknown),
      symptoms: (json['symptoms'] as List<dynamic>).cast<String>(),
      measurements: json['measurements'] as String? ?? 'Not entered',
      summary: json['summary'] as String? ?? '',
    );
  }

  factory VisitRecord.fromDatabaseRow(Map<String, Object?> row) {
    final decodedSymptoms = jsonDecode(row['symptoms_json']! as String);
    final tierName = row['tier']! as String;
    return VisitRecord(
      id: row['id']! as String,
      reference: row['patient_reference']! as String,
      date: DateTime.fromMillisecondsSinceEpoch(row['assessed_at']! as int),
      tier: Tier.values.firstWhere((value) => value.name == tierName,
          orElse: () => Tier.unknown),
      symptoms: (decodedSymptoms as List<dynamic>).cast<String>(),
      measurements: row['measurements']! as String,
      summary: row['summary']! as String,
    );
  }
}
