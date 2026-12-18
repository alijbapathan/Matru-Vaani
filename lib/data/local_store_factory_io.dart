import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'local_database.dart';
import 'local_store.dart';
import 'visit_record.dart';

Future<LocalStore> createLocalStore() async {
  if (defaultTargetPlatform == TargetPlatform.windows ||
      defaultTargetPlatform == TargetPlatform.linux) {
    sqfliteFfiInit();
    sqflite.databaseFactory = databaseFactoryFfi;
    final appDirectory = await getApplicationSupportDirectory();
    await sqflite.databaseFactory
        .setDatabasesPath(path.join(appDirectory.path, 'databases'));
  }
  final store = _SqliteLocalStore();
  await store.initialize();
  return store;
}

class _SqliteLocalStore implements LocalStore {
  @override
  String get storageLabel => 'SQLite on this device';

  @override
  bool get persistent => true;

  @override
  Future<void> initialize() async {
    await LocalDatabase.instance.database;
  }

  @override
  Future<List<VisitRecord>> listVisits() => LocalDatabase.instance.listVisits();

  @override
  Future<void> saveVisit(VisitRecord visit) =>
      LocalDatabase.instance.saveVisit(visit);

  @override
  Future<void> deleteVisit(String id) => LocalDatabase.instance.deleteVisit(id);

  @override
  Future<void> deleteAllVisits() => LocalDatabase.instance.deleteAllVisits();

  @override
  Future<List<LocalFacility>> listFacilities() =>
      LocalDatabase.instance.listFacilities();

  @override
  Future<void> saveFacility(LocalFacility facility) =>
      LocalDatabase.instance.saveFacility(facility);

  @override
  Future<void> deleteFacility(String id) =>
      LocalDatabase.instance.deleteFacility(id);
}
