import 'dart:async';

import 'package:ble_device_scanner/logic/device_filter.dart';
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

  Timer? _scanTimer;
  Timer? _refreshTimer;
  DateTime? _stoppedAt;

  bool bluetoohOff = false;
  bool isScanning = false;
  bool _busy = false;
  bool _disposed = false;

  int minRssi = -80;

  // getters
  bool get isBusy => _busy;

  Future<void> toggleScan() async {
    if (_busy) return;
    _busy = true;
    try {
      isScanning ? await stopScan() : await startScan();
    } finally {
      _busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> startScan() async {
    try {
      debugPrint('STEP 1: permission');

      permission = await _permissions.request();

      if (_disposed) return;

      debugPrint('STEP 2: result $permission');

      if (permission != BlePermission.granted) {
        notifyListeners();
        return;
      }

      bluetoohOff = !await _ble.isBluetoothOn();
      debugPrint('STEP 3: bluetooth off = $bluetoohOff');

      if (_disposed) return;

      if (bluetoohOff) {
        notifyListeners();
        return;
      }

      devices.clear();
      _stoppedAt = null;

      await _sub?.cancel();
      _sub = null;

      if (_disposed) return;

      _sub = _ble.results.listen(
        _onDevice,
        onError: (error) {
          debugPrint('BLE STREAM ERROR: $error');
        },
      );

      await _ble.startScan();
      // Screen may have been disposed while BLE scanning was starting.
      if (_disposed) {
        await stopScan();
        return;
      }
      debugPrint('STEP 4: scan started');
      isScanning = true;
      notifyListeners();

      // Automatically stop scanning after 15 seconds
      _scanTimer?.cancel();
      _scanTimer = Timer(const Duration(seconds: 15), stopScan);

      // Refresh the UI every second to update the visible devices list
      _refreshTimer?.cancel();
      _refreshTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        notifyListeners();
      });
    } catch (e) {
      debugPrint('SCAN ERROR: $e');
      if (!_disposed) {
        isScanning = false;
        notifyListeners();
      }

      await _sub?.cancel();
      _sub = null;

      try {
        await _ble.stopScan();
      } catch (stopError) {
        debugPrint('SCAN CLEANUP ERROR: $stopError');
      }
    }
  }

  Future<void> stopScan() async {
    _scanTimer?.cancel();
    _scanTimer = null;

    _refreshTimer?.cancel();
    _refreshTimer = null;

    _stoppedAt = DateTime.now();

    try {
      await _sub?.cancel();
      _sub = null;

      await _ble.stopScan();
    } catch (e) {
      debugPrint('STOP SCAN ERROR: $e');
    } finally {
      isScanning = false;

      if (!_disposed) {
        notifyListeners();
      }
    }
  }

  Future<void> openSettings() => openAppSettings();

  void setMinRssi(double value) {
    if (_disposed) return;
    
    minRssi = value.round();
    notifyListeners();
  }

  void _onDevice(ScannedDevice device) {
    if (_disposed) return;

    devices[device.id] = device;
    notifyListeners();
  }

  List<ScannedDevice> get visibleDeviceList {
    return visibleDevices(
      devices.values,
      minRssi: minRssi,
      now: _stoppedAt ?? DateTime.now(),
    );
  }

  @override
  void dispose() {
    _disposed = true;

    _scanTimer?.cancel();
    _scanTimer = null;

    _refreshTimer?.cancel();
    _refreshTimer = null;

    _sub?.cancel();
    _sub = null;

    super.dispose();
  }
}
