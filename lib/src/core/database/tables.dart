import 'package:drift/drift.dart';




class Inspections extends Table {

  TextColumn get id => text()();
  

  TextColumn get title => text().withLength(min: 1, max: 200)();
  TextColumn get description => text()();
  TextColumn get location => text().withLength(min: 1, max: 200)();
  

  TextColumn get status => textEnum<InspectionStatus>()();
    





  IntColumn get syncStatus => integer().withDefault(const Constant(1))();
  

  TextColumn get localImagePath => text().nullable()();
  

  TextColumn get remoteImageUrl => text().nullable()();
  

  DateTimeColumn get createdAt => dateTime()
      .withDefault(currentDateAndTime)();
  DateTimeColumn get lastUpdated => dateTime()
      .withDefault(currentDateAndTime)();
  
  @override
  Set<Column> get primaryKey => {id};
  
}




class SyncQueue extends Table {

  IntColumn get id => integer().autoIncrement()();
  

  TextColumn get entityId => text()();
  




  TextColumn get action => textEnum<SyncStatus>()();
  


  TextColumn get payload => text()();
  

  DateTimeColumn get createdAt => dateTime()
      .withDefault(currentDateAndTime)();
  DateTimeColumn get lastAttemptAt => dateTime().nullable()();
  

  IntColumn get retryCount => integer().withDefault(const Constant(0))();
  

  TextColumn get errorMessage => text().nullable()();
  
}






enum SyncStatus {
  synced(0),
  pendingInsert(1),
  pendingUpdate(2),
  error(3);
  
  final int value;
  const SyncStatus(this.value);
  
  static SyncStatus fromInt(int value) {
    return SyncStatus.values.firstWhere((e) => e.value == value);
  }
}


enum InspectionStatus {
  operativo('operativo'),
  mantenimiento('mantenimiento'),
  critico('critico');
  
  final String value;
  const InspectionStatus(this.value);
  
  static InspectionStatus fromString(String value) {
    return InspectionStatus.values.firstWhere((e) => e.value == value);
  }
}
