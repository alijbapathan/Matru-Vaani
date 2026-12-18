import 'local_store.dart';
import 'visit_record.dart';

class MemoryLocalStore implements LocalStore {
  final List<VisitRecord> _visits = [];
  final List<LocalFacility> _facilities = [];

  @override
  String get storageLabel => 'temporary memory';

  @override
  bool get persistent => false;

  @override
  Future<void> initialize() async {}

  @override
  Future<List<VisitRecord>> listVisits() async => List.of(_visits);

  @override
  Future<void> saveVisit(VisitRecord visit) async {
    _visits.removeWhere((existing) => existing.id == visit.id);
    _visits.insert(0, visit);
  }

  @override
  Future<void> deleteVisit(String id) async =>
      _visits.removeWhere((visit) => visit.id == id);

  @override
  Future<void> deleteAllVisits() async => _visits.clear();

  @override
  Future<List<LocalFacility>> listFacilities() async => List.of(_facilities);

  @override
  Future<void> saveFacility(LocalFacility facility) async {
    _facilities.removeWhere((existing) => existing.id == facility.id);
    _facilities.add(facility);
  }

  @override
  Future<void> deleteFacility(String id) async =>
      _facilities.removeWhere((facility) => facility.id == id);
}
