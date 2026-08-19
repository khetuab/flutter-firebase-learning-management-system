import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'loaders.dart';

class NetworkManager extends GetxController {
  static NetworkManager get instance => Get.find();

  final Connectivity _connectivity = Connectivity();
  late StreamSubscription<List<ConnectivityResult>> _connectivitySubscription;
  final Rx<ConnectivityResult> _connectionStatus = ConnectivityResult.none.obs;

  @override
  void onInit() {
    super.onInit();
    _connectivitySubscription =
        _connectivity.onConnectivityChanged.listen(_updateConnectionStatus);
  }

  void _updateConnectionStatus(List<ConnectivityResult> results)async {
    // Assuming you want to handle the first result in the list
    if (results.isNotEmpty) {
      _connectionStatus.value = results.first;
      if (_connectionStatus.value == ConnectivityResult.none) {
        TLoader.warningSnackBar(title: 'No Internet Connection');
      }
    }
  }

  // Future<void>  _updateConnectionStatus(ConnectivityResult result)async {
  //   _connectionStatus.value = result;
  //   if(_connectionStatus.value == ConnectivityResult.none){
  //     TLoader.customToast(message: 'no internet connection');
  //   }
  // }
  Future<bool> isConnected() async {
    try {
      final result = await _connectivity.checkConnectivity();
      if(result == ConnectivityResult.none){
        return false;
      } else{
        return true;
      }
    } catch (_) {
      return false;
    }
  }

  @override
  void onClose() {
    super.onClose();
    _connectivitySubscription.cancel();
  }
}
