import 'package:ble_device_scanner/core/ble_constants.dart';
import 'package:ble_device_scanner/models/scanned_device.dart';

List<ScannedDevice> visibleDevices(
  Iterable<ScannedDevice> devices, {
  required int minRssi,
  required DateTime now,
}) {
  final result = devices.where((d) {
    final hasServices = d.services.any(
      (services) => services.toLowerCase() == serviceUuid.toLowerCase(),
    );

    final isFresh =
        !now.isBefore(d.lastSeen) &&
        now.difference(d.lastSeen) <= const Duration(seconds: 10);

    final hasStrongSignal = d.rssi >= minRssi;

    return hasServices && hasStrongSignal && isFresh;
  }).toList();

  result.sort((a, b) => b.rssi.compareTo(a.rssi));

  return result;
}
