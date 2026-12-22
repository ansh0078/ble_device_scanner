import 'package:ble_device_scanner/core/ble_constants.dart';
import 'package:ble_device_scanner/models/scanned_device.dart';

List<ScannedDevice> visibleDevices(
  Iterable<ScannedDevice> all, {
    required int minRssi,
    required DateTime now,
  }
) {
  final list = all.where((d) {

    final hasRequiredServices = d.services.any((service) => service.toLowerCase() == serviceUuid.toLowerCase(),);


    final hasStrongSignal = d.rssi >= minRssi;

    final seenRecently = now.difference(d.lastSeen).inSeconds < 10 && !now.isBefore(d.lastSeen);

    return hasRequiredServices && hasStrongSignal && seenRecently;
  }).toList();

  list.sort((a, b) => b.rssi.compareTo(a.rssi));

  return list;
}