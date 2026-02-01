import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:field_ops/src/core/database/app_database.dart';



class InspectionsState extends Equatable {
  final List<Inspection> inspections;
  final int pendingCount;
  final bool isLoading;
  final String? error;

  const InspectionsState({
    this.inspections = const [],
    this.pendingCount = 0,
    this.isLoading = true,
    this.error,
  });

  InspectionsState copyWith({
    List<Inspection>? inspections,
    int? pendingCount,
    bool? isLoading,
    String? error,
  }) {
    return InspectionsState(
      inspections: inspections ?? this.inspections,
      pendingCount: pendingCount ?? this.pendingCount,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  @override
  List<Object?> get props => [inspections, pendingCount, isLoading, error];
}


class InspectionsCubit extends Cubit<InspectionsState> {
  final AppDatabase _db;
  
  StreamSubscription? _inspectionsSub;
  StreamSubscription? _syncQueueSub;

  InspectionsCubit(this._db) : super(const InspectionsState()) {
    _init();
  }

  void _init() {

    _inspectionsSub = _db.watchAllInspections().listen(
      (inspections) {
        emit(state.copyWith(
          inspections: inspections,
          isLoading: false,
        ));
      },
      onError: (e) {
        emit(state.copyWith(
          error: e.toString(),
          isLoading: false,
        ));
      },
    );


    _syncQueueSub = _db.watchPendingSyncCount().listen((count) {
      emit(state.copyWith(pendingCount: count));
    });
  }

  @override
  Future<void> close() {
    _inspectionsSub?.cancel();
    _syncQueueSub?.cancel();
    return super.close();
  }
}
