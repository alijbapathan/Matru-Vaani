import 'visit_record.dart';

abstract interface class LocalStore {
  String get storageLabel;
  bool get persistent;
  Future<void> initialize();
  Future<List<VisitRecord>> listVisits();
  Future<void> saveVisit(VisitRecord visit);
  Future<void> deleteVisit(String id);
  Future<void> deleteAllVisits();
  Future<List<LocalFacility>> listFacilities();
  Future<void> saveFacility(LocalFacility facility);
  Future<void> deleteFacility(String id);
}
