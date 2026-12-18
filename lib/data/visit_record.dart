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
    this.category = 'Pregnant woman',
    this.referralStatus = 'Not required',
  });

  final String id;
  final String reference;
  final DateTime date;
  final Tier tier;
  final List<String> symptoms;
  final String measurements;
  final String summary;
  final String category;
  final String referralStatus;

  Map<String, Object?> toDatabaseRow() => {
        'id': id,
        'patient_reference': reference,
        'assessed_at': date.millisecondsSinceEpoch,
        'tier': tier.name,
        'symptoms_json': jsonEncode(symptoms),
        'measurements': measurements,
        'summary': jsonEncode({
          'text': summary,
          'category': category,
          'referralStatus': referralStatus,
        }),
      };

  Map<String, Object?> toJson() => {
        'id': id,
        'reference': reference,
        'date': date.millisecondsSinceEpoch,
        'tier': tier.name,
        'symptoms': symptoms,
        'measurements': measurements,
        'summary': summary,
        'category': category,
        'referralStatus': referralStatus,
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
      category: json['category'] as String? ?? 'Pregnant woman',
      referralStatus: json['referralStatus'] as String? ?? 'Pending review',
    );
  }

  factory VisitRecord.fromDatabaseRow(Map<String, Object?> row) {
    final decodedSymptoms = jsonDecode(row['symptoms_json']! as String);
    final tierName = row['tier']! as String;
    final rawSummary = row['summary']! as String;
    String summaryText = rawSummary;
    String category = 'Pregnant woman';
    String referralStatus = tierName == 'red' ? 'Referral pending' : 'Recorded';
    if (rawSummary.startsWith('{')) {
      try {
        final meta = jsonDecode(rawSummary) as Map<String, dynamic>;
        summaryText = meta['text'] as String? ?? rawSummary;
        category = meta['category'] as String? ?? category;
        referralStatus = meta['referralStatus'] as String? ?? referralStatus;
      } catch (_) {
        // Fallback to plain string for legacy rows.
      }
    }
    return VisitRecord(
      id: row['id']! as String,
      reference: row['patient_reference']! as String,
      date: DateTime.fromMillisecondsSinceEpoch(row['assessed_at']! as int),
      tier: Tier.values.firstWhere((value) => value.name == tierName,
          orElse: () => Tier.unknown),
      symptoms: (decodedSymptoms as List<dynamic>).cast<String>(),
      measurements: row['measurements']! as String,
      summary: summaryText,
      category: category,
      referralStatus: referralStatus,
    );
  }
}

class LocalFacility {
  const LocalFacility({
    required this.id,
    required this.name,
    required this.address,
    required this.phone,
  });

  final String id;
  final String name;
  final String address;
  final String phone;

  Map<String, Object?> toDatabaseRow() => {
        'id': id,
        'name': name,
        'address': address,
        'phone': phone,
        'verified': 1,
      };

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        'address': address,
        'phone': phone,
      };

  factory LocalFacility.fromJson(Map<String, dynamic> json) => LocalFacility(
        id: json['id'] as String,
        name: json['name'] as String,
        address: json['address'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
      );

  factory LocalFacility.fromDatabaseRow(Map<String, Object?> row) =>
      LocalFacility(
        id: row['id']! as String,
        name: row['name']! as String,
        address: row['address']! as String,
        phone: row['phone']! as String,
      );
}
