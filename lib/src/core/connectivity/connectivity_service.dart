
import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

class ConnectivityCubit extends Cubit<bool> {
  final _connectivity = Connectivity();
  final _internetChecker = InternetConnection();
  
  StreamSubscription? _connectivitySub;
  StreamSubscription? _internetSub;
  
  bool _hasConnectivity = false;
  bool _hasInternet = false;

  ConnectivityCubit() : super(false) {
    _initialize();
  }
  
  void _initialize() {
    _connectivitySub = _connectivity.onConnectivityChanged.listen((results) {
      _hasConnectivity = results.any((r) => 
        r == ConnectivityResult.wifi || r == ConnectivityResult.mobile
      );
      _updateStatus();
    });
    
    _internetSub = _internetChecker.onStatusChange.listen((status) {
      _hasInternet = status == InternetStatus.connected;
      _updateStatus();
    });
    
    _checkInitialStatus();
  }
  
  Future<void> _checkInitialStatus() async {
    final results = await _connectivity.checkConnectivity();
    _hasConnectivity = results.any((r) => 
      r == ConnectivityResult.wifi || r == ConnectivityResult.mobile
    );
    _hasInternet = await _internetChecker.hasInternetAccess;
    _updateStatus();
  }
  
  void _updateStatus() {
    final isConnected = _hasConnectivity && _hasInternet;
    if (state != isConnected) {
      emit(isConnected);
    }
  }
  
  @override
  Future<void> close() {
    _connectivitySub?.cancel();
    _internetSub?.cancel();
    return super.close();
  }
}
