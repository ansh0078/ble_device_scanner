import 'dart:async';

import 'package:ble_device_scanner/services/ble_service.dart';
import 'package:flutter/material.dart';

enum LinkState { connecting, discovering, ready, disconnected, failed }

class DeviceViewModel extends ChangeNotifier {
  final BleManager _ble = BleManager();

  final String deviceId;

  DeviceViewModel({required this.deviceId});

  LinkState state = LinkState.disconnected;

  StreamSubscription? _connectionSub;

  // Setters
  bool _busy = false;
  bool _disposed = false;

  // Getters
  bool get isBusy => _busy;
  bool get isConnected => state == LinkState.ready;
  bool get isDisconnected => state == LinkState.disconnected;

  Future<void> connect() async {
    if (_busy) return;
    _busy = true;
    _setState(LinkState.connecting);

    await _connectionSub?.cancel();
    _connectionSub = _ble.connectionState(deviceId).listen((isConnected) {
      if (_disposed) return;

      if (!isConnected && !_busy) {
        _setState(LinkState.disconnected);
      }
    });

    try {
      await _ble.connect(deviceId);
      if (_disposed) {
        await _ble.disconnect(deviceId);
        return;
      }

      _setState(LinkState.discovering);
    } catch (e) {
      debugPrint("Connection failed");

      try {
        await _ble.disconnect(deviceId);
      } catch (disconnectError) {
        debugPrint('Disconnect cleanup failed: $disconnectError');
      }

      _setState(LinkState.failed);
    } finally {
      _busy = false;
    }
  }

  Future<void> disconnect() async {
    if (_busy || _disposed) return;

    _busy = true;

    try {
      await _ble.disconnect(deviceId);
      _setState(LinkState.disconnected);
    } catch (e) {
      debugPrint('Disconnect failed: $e');
    } finally {
      _busy = false;
    }
  }

  void _setState(LinkState value) {
    if (_disposed) return;
    state = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _connectionSub?.cancel();
    _ble.disconnect(deviceId);
    super.dispose();
  }
}
