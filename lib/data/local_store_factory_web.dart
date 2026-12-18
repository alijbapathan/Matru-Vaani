import 'dart:convert';

import 'package:web/web.dart' as web;

import 'local_store.dart';
import 'visit_record.dart';

const _visitStorageKey = 'matru_vaani.astha_visits.v1';
const _facilityStorageKey = 'matru_vaani.facilities.v1';

Future<LocalStore> createLocalStore() async {
  final store = _BrowserLocalStore();
  await store.initialize();
  return store;
}

class _BrowserLocalStore implements LocalStore {
  @override
  String get storageLabel => 'Browser local storage';

  @override
  bool get persistent => true;

  @override
  Future<void> initialize() async {
    if (web.window.localStorage.getItem(_visitStorageKey) == null) {
      web.window.localStorage.setItem(_visitStorageKey, '[]');
    }
    if (web.window.localStorage.getItem(_facilityStorageKey) == null) {
      web.window.localStorage.setItem(_facilityStorageKey, '[]');
    }
  }

  @override
  Future<List<VisitRecord>> listVisits() async {
    final raw = web.window.localStorage.getItem(_visitStorageKey) ?? '[]';
    final rows = jsonDecode(raw) as List<dynamic>;
    final visits = rows
        .map((row) => VisitRecord.fromJson(
            Map<String, dynamic>.from(row as Map<dynamic, dynamic>)))
        .toList();
    visits.sort((a, b) => b.date.compareTo(a.date));
    return visits;
  }

  @override
  Future<void> saveVisit(VisitRecord visit) async {
    final visits = await listVisits();
    visits.removeWhere((existing) => existing.id == visit.id);
    visits.insert(0, visit);
    web.window.localStorage.setItem(_visitStorageKey,
        jsonEncode(visits.map((record) => record.toJson()).toList()));
  }

  @override
  Future<void> deleteVisit(String id) async {
    final visits = await listVisits()..removeWhere((visit) => visit.id == id);
    web.window.localStorage.setItem(_visitStorageKey,
        jsonEncode(visits.map((record) => record.toJson()).toList()));
  }

  @override
  Future<void> deleteAllVisits() async {
    web.window.localStorage.setItem(_visitStorageKey, '[]');
  }

  @override
  Future<List<LocalFacility>> listFacilities() async {
    final raw = web.window.localStorage.getItem(_facilityStorageKey) ?? '[]';
    final rows = jsonDecode(raw) as List<dynamic>;
    return rows
        .map((row) => LocalFacility.fromJson(
            Map<String, dynamic>.from(row as Map<dynamic, dynamic>)))
        .toList();
  }

  @override
  Future<void> saveFacility(LocalFacility facility) async {
    final list = await listFacilities();
    list.removeWhere((item) => item.id == facility.id);
    list.add(facility);
    web.window.localStorage.setItem(_facilityStorageKey,
        jsonEncode(list.map((item) => item.toJson()).toList()));
  }

  @override
  Future<void> deleteFacility(String id) async {
    final list = await listFacilities()..removeWhere((item) => item.id == id);
    web.window.localStorage.setItem(_facilityStorageKey,
        jsonEncode(list.map((item) => item.toJson()).toList()));
  }
}
