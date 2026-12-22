// import 'package:ble_device_scanner/core/ble_constants.dart';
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
    platformConfig: PlatformConfig(
      android: AndroidOptions(legacy: true)
    ),
    // scanFilter: ScanFilter(withServices: [serviceUuid]),
  );

  Future<void> stopScan() => UniversalBle.stopScan();
}
