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

  test('removes devices not seen for 10 seconds', () {
    final result = visibleDevices(
      [device('new', age: 9), device('old', age: 10)],
      minRssi: -80,
      now: now,
    );
    expect(result.map((d) => d.id), ['new']);
  });

  test('puts the strongest device first', () {
    final result = visibleDevices(
      [device('weak', rssi: -70), device('strong', rssi: -40)],
      minRssi: -80,
      now: now,
    );
    expect(result.map((d) => d.id), ['strong', 'weak']);
  });

  test('hides devices with another service', () {
    final other = ScannedDevice(
      id: 'x',
      name: 'Other',
      rssi: -50,
      lastSeen: now,
      services: ['0000180f-0000-1000-8000-00805f9b34fb'],
    );
    expect(visibleDevices([other], minRssi: -80, now: now), isEmpty);
  });
}
