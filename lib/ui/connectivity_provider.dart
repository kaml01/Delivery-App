import 'dart:async';
import 'dart:io';

import 'package:connectivity/connectivity.dart';
import 'package:flutter/cupertino.dart';


class ConnectivityProvider extends ChangeNotifier{

  ConnectivityResult _connectivityResult = ConnectivityResult.none;
  StreamSubscription<ConnectivityResult>? _subscription;

  ConnectivityProvider() {
    _checkInitialConnectivity();
    _subscribeToConnectivityChanges();
  }

  ConnectivityResult get connectivityResult => _connectivityResult;

  Future<void> _checkInitialConnectivity() async {
    _connectivityResult = await Connectivity().checkConnectivity();
    notifyListeners();
  }

  void _subscribeToConnectivityChanges() {
    _subscription = Connectivity().onConnectivityChanged.listen((result) {
      _connectivityResult = result;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}