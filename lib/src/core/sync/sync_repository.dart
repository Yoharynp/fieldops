
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:drift/drift.dart';
import 'package:logger/logger.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:field_ops/src/core/database/app_database.dart';

import 'package:field_ops/src/core/connectivity/connectivity_service.dart';

class SyncRepository {
  final AppDatabase _database;
  final SupabaseClient _supabase;
  final ConnectivityCubit _connectivity;
  final Logger _logger = Logger();
  
  Timer? _syncTimer;
  RealtimeChannel? _subscription;
  bool _isSyncing = false;
  
  static const int _maxRetries = 5;
  static const Duration _syncInterval = Duration(seconds: 30);
  
  SyncRepository({
    required AppDatabase database,
    required SupabaseClient supabase,
    required ConnectivityCubit connectivity,
  })  : _database = database,
        _supabase = supabase,
        _connectivity = connectivity;
  



  

  Future<String> saveInspectionOffline({
    required String title,
    required String description,
    required String location,
    required String status,
    String? localImagePath,
    String? existingId,
  }) async {


    try {
      final isUpdate = existingId != null;
      final id = existingId ?? _generateUUID();
      

      final inspection = InspectionsCompanion(
        id: Value(id),
        title: Value(title),
        description: Value(description),
        location: Value(location),
        status: Value(status),
        localImagePath: Value(localImagePath),
        syncStatus: Value(
          isUpdate ? SyncStatus.pendingUpdate.value : SyncStatus.pendingInsert.value,
        ),
        lastUpdated: Value(DateTime.now()),
      );
      
      if (isUpdate) {
        final existing = await _database.getInspectionById(id);
        if (existing == null) throw Exception('Inspection not found');
        
        await _database.updateInspection(
          existing.copyWith(
            title: title,
            description: description,
            location: location,
            status: status,
            localImagePath: Value(localImagePath),
            syncStatus: SyncStatus.pendingUpdate.value,
            lastUpdated: DateTime.now(),
          ),
        );
      } else {
        await _database.createInspection(inspection);
      }
      

      final payload = {
        'id': id,
        'title': title,
        'description': description,
        'location': location,
        'status': status,
        'local_image_path': localImagePath,
      };
      

      await _database.addToSyncQueue(
        entityId: id,
        action: isUpdate ? 'UPDATE' : 'CREATE',
        payload: jsonEncode(payload),
      );
      
      _logger.i('✅ Inspection saved offline: $id (${isUpdate ? "UPDATE" : "CREATE"})');
      

      if (_connectivity.state) {
        unawaited(_processSyncQueue());
      }
      
      return id;
      
    } catch (e, stackTrace) {
      _logger.e('❌ Error saving inspection offline', error: e, stackTrace: stackTrace);
      rethrow;
    }
  }
  



  

  void startSyncMonitor() {
    _logger.i('🔄 Starting sync monitor...');
    

    _connectivity.stream.listen((isConnected) {
      if (isConnected && !_isSyncing) {
        _logger.i('🌐 Internet available - triggering sync');
        unawaited(_performInitialSync());
        unawaited(_processSyncQueue());
      }
    });
    

    _syncTimer = Timer.periodic(_syncInterval, (timer) {
      if (_connectivity.state && !_isSyncing) {
        unawaited(_processSyncQueue());
      }
    });


    _subscribeToRealtime();


    if (_connectivity.state) {
      unawaited(_performInitialSync());
    }
  }


  Future<void> _performInitialSync() async {
    try {
      _logger.i('⬇️ Starting Initial Sync (Pull)...');
      

      final remoteResponse = await _supabase.from('inspections').select();
      final remoteList = List<Map<String, dynamic>>.from(remoteResponse);
      final localList = await _database.getAllInspections();
      

      final localMap = {for (var i in localList) i.id: i};
      final remoteIds = <String>{};
      

      for (final remote in remoteList) {
        final id = remote['id'] as String;
        remoteIds.add(id);
        
        final local = localMap[id];
        
        if (local == null) {

          _logger.i('⬇️ Pull INSERT: $id');
          await _database.createInspection(InspectionsCompanion(
            id: Value(id),
            title: Value(remote['title']),
            description: Value(remote['description']),
            location: Value(remote['location']),
            status: Value(remote['status']),
            remoteImageUrl: Value(remote['image_url']),
            syncStatus: Value(SyncStatus.synced.value),
            lastUpdated: Value(DateTime.parse(remote['updated_at'])),
          ));
        } else {

          if (local.syncStatus == SyncStatus.synced.value) {
            final remoteDate = DateTime.parse(remote['updated_at']);

            if (remoteDate.isAfter(local.lastUpdated)) {
               _logger.i('⬇️ Pull UPDATE: $id');
               await _database.updateInspection(local.copyWith(
                  title: remote['title'],
                  description: remote['description'],
                  location: remote['location'],
                  status: remote['status'],
                  remoteImageUrl: Value(remote['image_url']),
                  lastUpdated: remoteDate,
               ));
            }
          }
        }
      }
      


      for (final local in localList) {
        if (local.syncStatus == SyncStatus.synced.value && !remoteIds.contains(local.id)) {
          _logger.i('⬇️ Pull DELETE: ${local.id}');
          await _database.deleteInspection(local.id);
        }
      }
      
      _logger.i('✅ Initial Sync completed');
      
    } catch (e, stackTrace) {
      _logger.e('❌ Error during Initial Sync', error: e, stackTrace: stackTrace);
    }
  }
  

  void stopSyncMonitor() {
    _syncTimer?.cancel();
    _syncTimer = null;
    _supabase.removeChannel(_subscription!);
    _subscription = null;
    _logger.i('⏸️ Sync monitor stopped');
  }
  

  Future<void> _processSyncQueue() async {
    if (_isSyncing) {
      _logger.w('⚠️ Sync already in progress, skipping...');
      return;
    }
    
    if (!_connectivity.state) {
      _logger.w('⚠️ No internet connection, skipping sync...');
      return;
    }
    
    _isSyncing = true;
    
    try {

      final tasks = await _database.getPendingSyncTasks();
      
      if (tasks.isEmpty) {
        _logger.i('✅ Sync queue is empty');
        return;
      }
      
      _logger.i('🔄 Processing ${tasks.length} sync tasks...');
      

      for (final task in tasks) {
        await _processSyncTask(task);
      }
      
      _logger.i('✅ Sync queue processed successfully');
      
    } catch (e, stackTrace) {
      _logger.e('❌ Error processing sync queue', error: e, stackTrace: stackTrace);
    } finally {
      _isSyncing = false;
    }
  }
  

  Future<void> _processSyncTask(SyncQueueData task) async {
    try {
      _logger.i('📤 Syncing task #${task.id} - ${task.action} ${task.entityId}');
      

      final payload = jsonDecode(task.payload) as Map<String, dynamic>;
      final localImagePath = payload['local_image_path'] as String?;
      
      String? remoteImageUrl;
      

      if (localImagePath != null && localImagePath.isNotEmpty) {
        remoteImageUrl = await _uploadImageToSupabase(
          localImagePath,
          task.entityId,
        );
        _logger.i('📷 Image uploaded: $remoteImageUrl');
      }
      

      final supabaseData = {
        'id': task.entityId,
        'title': payload['title'],
        'description': payload['description'],
        'location': payload['location'],
        'status': payload['status'],
        'image_url': remoteImageUrl,
        'updated_at': DateTime.now().toIso8601String(),
      };
      

      if (task.action == 'CREATE' || task.action == 'UPDATE') {

        await _supabase
            .from('inspections')
            .upsert(supabaseData, onConflict: 'id');
        
        _logger.i('✅ Upserted to Supabase: ${task.entityId}');
      } else if (task.action == 'DELETE') {
        await _supabase
            .from('inspections')
            .delete()
            .eq('id', task.entityId);
        
        _logger.i('✅ Deleted from Supabase: ${task.entityId}');
      }
      

      await _database.markInspectionAsSynced(task.entityId, remoteImageUrl);
      

      await _database.removeSyncTask(task.id);
      
      _logger.i('✅ Task #${task.id} completed successfully');
      
    } catch (e, stackTrace) {
      _logger.e(
        '❌ Error syncing task #${task.id}',
        error: e,
        stackTrace: stackTrace,
      );
      

      if (task.retryCount >= _maxRetries) {

        _logger.e('💥 Task #${task.id} failed permanently after $_maxRetries attempts');
        
        await _database.markSyncTaskError(task.id, e.toString());
        await _database.markInspectionAsError(task.entityId);
      } else {

        await _database.incrementRetryCount(task.id);
        

        final backoffSeconds = _calculateBackoff(task.retryCount);
        _logger.w('🔁 Retrying task #${task.id} in $backoffSeconds seconds...');
        
        await Future.delayed(Duration(seconds: backoffSeconds));
      }
    }
  }
  



  

  Future<String> _uploadImageToSupabase(String localPath, String inspectionId) async {
    try {
      final file = File(localPath);
      final fileExt = localPath.split('.').last;
      final fileName = '${inspectionId}_${DateTime.now().millisecondsSinceEpoch}.$fileExt';
      final storagePath = 'inspections/$fileName';
      

      await _supabase.storage
          .from('inspection-images')
          .upload(storagePath, file);
      

      final publicUrl = _supabase.storage
          .from('inspection-images')
          .getPublicUrl(storagePath);
      
      return publicUrl;
      
    } catch (e) {
      _logger.e('❌ Error uploading image to Supabase', error: e);
      rethrow;
    }
  }
  

  int _calculateBackoff(int retryCount) {

    return (2 << retryCount).clamp(1, 60);
  }
  

  String _generateUUID() {
    return const Uuid().v4();
  }
  

  Future<void> forceSyncNow() async {
    await _processSyncQueue();
  }
  

  Future<int> getPendingCount() async {
    return await _database.countPendingSyncTasks();
  }





  void _subscribeToRealtime() {
    _subscription = _supabase.channel('public:inspections')
      .onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'inspections',
        callback: (payload) async {
          _logger.i('🔔 Realtime Update: ${payload.eventType}');
          
          switch (payload.eventType) {
            case PostgresChangeEvent.insert:
              await _handleRemoteInsert(payload.newRecord);
              break;
            case PostgresChangeEvent.update:
              await _handleRemoteUpdate(payload.newRecord);
              break;
            case PostgresChangeEvent.delete:
              await _handleRemoteDelete(payload.oldRecord);
              break;
            default:
              break;
          }
        },
      )
      .subscribe();
      
    _logger.i('📡 Subscribed to realtime changes');
  }

  Future<void> _handleRemoteInsert(Map<String, dynamic> record) async {
    final id = record['id'] as String;
    final existing = await _database.getInspectionById(id);
    
    if (existing == null) {
      _logger.i('📥 Remote INSERT: $id');
      await _database.createInspection(InspectionsCompanion(
        id: Value(id),
        title: Value(record['title']),
        description: Value(record['description']),
        location: Value(record['location']),
        status: Value(record['status']),
        remoteImageUrl: Value(record['image_url']),
        syncStatus: Value(SyncStatus.synced.value),
        lastUpdated: Value(DateTime.parse(record['updated_at'])),
      ));
    }
  }

  Future<void> _handleRemoteUpdate(Map<String, dynamic> record) async {
    final id = record['id'] as String;
    final existing = await _database.getInspectionById(id);
    
    if (existing != null) {

      if (existing.syncStatus == SyncStatus.synced.value) {
        _logger.i('📥 Remote UPDATE: $id');
        await _database.updateInspection(existing.copyWith(
          title: record['title'],
          description: record['description'],
          location: record['location'],
          status: record['status'],
          remoteImageUrl: Value(record['image_url']),
          lastUpdated: DateTime.parse(record['updated_at']),
        ));
      } else {
        _logger.w('⚠️ Ignoring remote UPDATE for $id (pending local changes)');
      }
    }
  }

  Future<void> _handleRemoteDelete(Map<String, dynamic> record) async {
    final id = record['id'] as String;
    _logger.i('🗑️ Remote DELETE: $id');
    await _database.deleteInspection(id);
  }
  
  void dispose() {
    stopSyncMonitor();
  }
}
