import 'dart:async';
import 'dart:typed_data';

import 'package:ble_device_scanner/core/ble_constants.dart';
import 'package:ble_device_scanner/services/ble_service.dart';
import 'package:flutter/material.dart';

enum LinkState { connecting, discovering, ready, disconnected, failed }

class DeviceViewModel extends ChangeNotifier {
  final BleManager _ble = BleManager();
  final String deviceId;

  DeviceViewModel({required this.deviceId});

  LinkState state = LinkState.disconnected;

  StreamSubscription<Uint8List>? _valueSub;
  StreamSubscription<bool>? _connectionSub;
  final List<String> receivedData = [];

  // Setters
  bool _busy = false;
  bool _disposed = false;

  // Getters
  bool get isBusy => _busy;
  bool get isConnected =>
      state == LinkState.discovering || state == LinkState.ready;

  void _addValue(List<int> bytes) {
    if (_disposed) return;

    final hex = bytes
        .map((b) => b.toRadixString(16).padLeft(2, "0").toUpperCase())
        .join(' ');
    receivedData.insert(0, hex);
    notifyListeners();
  }

  Future<void> connect() async {
    if (_busy || _disposed) return;

    _busy = true;
    receivedData.clear();
    _setState(LinkState.connecting);

    try {
      await _stopValues();
      await _connectionSub?.cancel();

      _connectionSub = _ble.connectionState(deviceId).listen((connected) {
        if (!connected && isConnected) {
          _stopValues();
          _setState(LinkState.disconnected);
        }
      });

      await _ble.connect(deviceId);

      if (_disposed) {
        await _ble.disconnect(deviceId);
        return;
      }

      _setState(LinkState.discovering);

      final services = await _ble.discoverService(deviceId);

      final found = services.any(
        (s) =>
            s.uuid.toLowerCase() == serviceUuid &&
            s.characteristics.any(
              (c) => c.uuid.toLowerCase() == characteristicUuid,
            ),
      );
      if (!found) throw Exception("Service or characteristic not found");

      _addValue(await _ble.readCharacteristic(deviceId));
      if (_disposed || state != LinkState.discovering) return;

      _valueSub = _ble.value(deviceId).listen(_addValue);
      await _ble.subscribeToNotifications(deviceId);
      if (state == LinkState.discovering) _setState(LinkState.ready);
    } catch (e, stackTrace) {
      debugPrint('BLE ERROR: $e');
      await _stopValues();
      debugPrint('STACK TRACE: $stackTrace');

      if (state == LinkState.disconnected) return; // dropped in midway

      try {
        await _ble.disconnect(deviceId);
      } catch (_) {
        _setState(LinkState.failed);
      }

      _setState(LinkState.failed);
    } finally {
      _busy = false;

      if (!_disposed) notifyListeners();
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

  Future<void> _stopValues() async {
    await _valueSub?.cancel();
    _valueSub = null;
  }

  void _setState(LinkState value) {
    if (_disposed) return;
    state = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_cleanUp());
    super.dispose();
  }

  Future<void> _cleanUp() async {
    await _connectionSub?.cancel();
    await _stopValues();

    try {
      await _ble.unsubscribeFromNotifications(deviceId);
    } catch (e) {
      debugPrint('Unsubscribe skipped: $e'); // already disconnected
    }

    try {
      await _ble.disconnect(deviceId);
    } catch (e) {
      debugPrint('Disconnect skipped: $e');
    }
  }
}
