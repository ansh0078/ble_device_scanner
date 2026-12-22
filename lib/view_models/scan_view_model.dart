import 'dart:async';

import 'package:ble_device_scanner/models/scanned_device.dart';
import 'package:ble_device_scanner/services/ble_service.dart';
import 'package:ble_device_scanner/services/permission_service.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

class ScanViewModel extends ChangeNotifier {
  final _permissions = PermissionService();
  final _ble = BleManager();
  final devices = <String, ScannedDevice>{};
  StreamSubscription<ScannedDevice>? _sub;

  BlePermission? permission;

  bool bluetoohOff = false;
  bool isScanning = false;
  bool _busy = false;

  int minRssi = -80;

  Future<void> toggleScan() async {
    if (_busy) return;
    _busy = true;
    try {
      isScanning ? await stopScan() : await startScan();
    } finally {
      _busy = false;
    }
  }

  Future<void> startScan() async {
    try {
      permission = await _permissions.request();

      if (permission == BlePermission.granted) {
        bluetoohOff = !await _ble.isBluetoothOn();

        if (!bluetoohOff) {
          devices.clear();
          await _sub?.cancel();
          _sub = _ble.results.listen(_onDevice);
          await _ble.startScan();
          isScanning = true;
        }
      }
    } catch (e) {
      debugPrint('SCAN ERROR: $e');
    }
    notifyListeners();
  }

  Future<void> stopScan() async {
    await _sub?.cancel();
    await _ble.stopScan();
    isScanning = false;
    notifyListeners();
  }

  Future<void> openSettings() => openAppSettings();

  void setMinRssi(double value) {
    minRssi = value.round();
    notifyListeners();
  }

  void _onDevice(ScannedDevice device) {
    if (device.rssi < minRssi) {
      devices.remove(device.id);
      notifyListeners();
      return;
    }
    debugPrint('${device.name} ${device.id} ${device.rssi}');

    devices[device.id] = device;
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    _ble.stopScan();
    super.dispose();
  }
}
