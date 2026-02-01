import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'tables.dart';
export 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Inspections, SyncQueue])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;
  
  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {

      },
    );
  }
  



  

  Stream<List<Inspection>> watchAllInspections() {
    return (select(inspections)
          ..orderBy([
            (t) => OrderingTerm(
                  expression: t.lastUpdated,
                  mode: OrderingMode.desc,
                ),
          ]))
        .watch();
  }


  Future<List<Inspection>> getAllInspections() {
    return select(inspections).get();
  }
  

  Future<Inspection?> getInspectionById(String id) {
    return (select(inspections)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }
  

  Future<int> createInspection(InspectionsCompanion inspection) async {
    return await into(inspections).insert(inspection);
  }
  

  Future<bool> updateInspection(Inspection inspection) async {
    return await update(inspections).replace(inspection);
  }
  

  Future<int> deleteInspection(String id) async {
    return await (delete(inspections)..where((t) => t.id.equals(id))).go();
  }
  

  Future<int> markInspectionAsSynced(String id, String? remoteImageUrl) {
    return (update(inspections)..where((t) => t.id.equals(id)))
        .write(InspectionsCompanion(
      syncStatus: Value(SyncStatus.synced.value),
      remoteImageUrl: Value(remoteImageUrl),
      lastUpdated: Value(DateTime.now()),
    ));
  }
  

  Future<int> markInspectionAsError(String id) {
    return (update(inspections)..where((t) => t.id.equals(id)))
        .write(InspectionsCompanion(
      syncStatus: Value(SyncStatus.error.value),
      lastUpdated: Value(DateTime.now()),
    ));
  }
  



  

  Future<int> addToSyncQueue({
    required String entityId,
    required String action,
    required String payload,
  }) async {
    return await into(syncQueue).insert(
      SyncQueueCompanion(
        entityId: Value(entityId),
        action: Value(action),
        payload: Value(payload),
        createdAt: Value(DateTime.now()),
      ),
    );
  }
  

  Future<List<SyncQueueData>> getPendingSyncTasks() {
    return (select(syncQueue)
          ..orderBy([
            (t) => OrderingTerm(expression: t.createdAt),
          ]))
        .get();
  }
  

  Future<int> removeSyncTask(int taskId) {
    return (delete(syncQueue)..where((t) => t.id.equals(taskId))).go();
  }
  

  Future<int> incrementRetryCount(int taskId) async {
    final task = await (select(syncQueue)..where((t) => t.id.equals(taskId)))
        .getSingle();
    
    return (update(syncQueue)..where((t) => t.id.equals(taskId)))
        .write(SyncQueueCompanion(
      retryCount: Value(task.retryCount + 1),
      lastAttemptAt: Value(DateTime.now()),
    ));
  }
  

  Future<int> markSyncTaskError(int taskId, String errorMessage) {
    return (update(syncQueue)..where((t) => t.id.equals(taskId)))
        .write(SyncQueueCompanion(
      errorMessage: Value(errorMessage),
      lastAttemptAt: Value(DateTime.now()),
    ));
  }
  

  Future<int> clearSyncQueue() {
    return delete(syncQueue).go();
  }
  

  Future<int> countPendingSyncTasks() async {
    final count = countAll();
    final query = selectOnly(syncQueue)..addColumns([count]);
    return await query.map((row) => row.read(count)!).getSingle();
  }

  Stream<int> watchPendingSyncCount() {
    final count = countAll();
    final query = selectOnly(syncQueue)..addColumns([count]);
    return query.map((row) => row.read(count)!).watchSingle();
  }
}





LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'field_ops_v1.sqlite'));
    
    return NativeDatabase.createInBackground(
      file,
      logStatements: true,
    );
  });
}
