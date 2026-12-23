// import 'package:ble_device_scanner/core/ble_constants.dart';
import 'dart:typed_data';

import 'package:ble_device_scanner/core/ble_constants.dart';
import 'package:ble_device_scanner/models/scanned_device.dart';
import 'package:universal_ble/universal_ble.dart';

class BleManager {
  Stream<ScannedDevice> get results => UniversalBle.scanStream.map(
    (d) => ScannedDevice(
      id: d.deviceId,
      name: d.name ?? 'Unknown',
      rssi: d.rssi ?? -100,
      lastSeen: DateTime.now(),
      services: d.services,
    ),
  );

  Future<bool> isBluetoothOn() async =>
      await UniversalBle.getBluetoothAvailabilityState() ==
      AvailabilityState.poweredOn;

  Future<void> startScan() => UniversalBle.startScan(
    platformConfig: PlatformConfig(android: AndroidOptions(legacy: true)),
    // scanFilter: ScanFilter(withServices: [serviceUuid]),
  );

  Future<void> stopScan() => UniversalBle.stopScan();

  Future<void> connect(String devicceId) async {
    await UniversalBle.connect(devicceId, timeout: const Duration(seconds: 10));
  }

  Future<void> disconnect(String deviceId) async {
    await UniversalBle.disconnect(deviceId);
  }

  Stream<bool> connectionState(String deviceId) {
    return UniversalBle.connectionStream(deviceId);
  }

  Future<List<BleService>> discoverService(String deviceId) async {
    return await UniversalBle.discoverServices(deviceId);
  }

  Future<List<int>> readCharacteristic(String deviceId) async {
    return await UniversalBle.read(deviceId, serviceUuid, characteristicUuid);
  }

  Future<void> subscribeToNotifications(String deviceId) async {
    await UniversalBle.setNotifiable(
      deviceId,
      serviceUuid,
      characteristicUuid,
      BleInputProperty.notification,
    );
  }

  Stream<Uint8List> Function(
    String deviceId,
    String characteristicId, {
    String? serviceId,
  })
  get characteristicValueStream => UniversalBle.characteristicValueStream;
}
