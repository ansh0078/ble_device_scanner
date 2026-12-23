import 'package:ble_device_scanner/core/ble_constants.dart';
import 'package:ble_device_scanner/logic/device_filter.dart';
import 'package:ble_device_scanner/models/scanned_device.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 1, 1, 12);

  ScannedDevice device(String id, {int rssi = -50, int age = 0}) =>
      ScannedDevice(
        id: id,
        name: 'Test',
        rssi: rssi,
        lastSeen: now.subtract(Duration(seconds: age)),
        services: [serviceUuid],
      );

  test('hides weak devices, keeps the threshold value', () {
    final result = visibleDevices(
      [device('a', rssi: -80), device('b', rssi: -81)],
      minRssi: -80,
      now: now,
    );
    expect(result.map((d) => d.id), ['a']);
  });
}