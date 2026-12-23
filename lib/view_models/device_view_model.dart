import 'dart:async';

import 'package:ble_device_scanner/core/ble_constants.dart';
import 'package:ble_device_scanner/services/ble_service.dart';
import 'package:flutter/material.dart';

enum LinkState { connecting, discovering, ready, disconnected, failed }

class DeviceViewModel extends ChangeNotifier {
  final BleManager _ble = BleManager();
  final String deviceId;

  DeviceViewModel({required this.deviceId});

  LinkState state = LinkState.disconnected;

  StreamSubscription? _connectionSub;
  List<int> receivedData = [];

  // Setters
  bool _busy = false;
  bool _disposed = false;

  // Getters
  bool get isBusy => _busy;
  bool get isConnected =>
      state == LinkState.discovering || state == LinkState.ready;

  Future<void> connect() async {
    if (_busy || _disposed) return;

    _busy = true;
    _setState(LinkState.connecting);

    try {
      await _connectionSub?.cancel();

      _connectionSub = _ble
          .connectionState(deviceId)
          .listen(
            (connected) {
              if (_disposed || _busy) return;

              if (!connected) {
                debugPrint('Device disconnected unexpectedly');
                _setState(LinkState.disconnected);
              }
            },
            onError: (error) {
              debugPrint('CONNECTION STREAM ERROR: $error');
              if (!_disposed && !_busy) {
                _setState(LinkState.disconnected);
              }
            },
          );

      await _ble.connect(deviceId);

      if (_disposed) {
        await _ble.disconnect(deviceId);
        return;
      }

      _setState(LinkState.discovering);

      final services = await _ble.discoverService(deviceId);
      final serviceExists = services.any(
        (service) => service.uuid.toLowerCase() == serviceUuid.toLowerCase(),
      );

      if (!serviceExists) {
        throw Exception('Required BLE service not found');
      }

      _setState(LinkState.ready);
    } catch (e, stackTrace) {
      debugPrint('BLE ERROR: $e');
      debugPrint('STACK TRACE: $stackTrace');

      try {
        await _ble.disconnect(deviceId);
      } catch (disconnectError) {
        debugPrint('CLEANUP DISCONNECT ERROR: $disconnectError');
      }

      _setState(LinkState.failed);
    } finally {
      _busy = false;

      if (!_disposed) {
        notifyListeners();
      }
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

      if (!_disposed) {
        notifyListeners();
      }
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
