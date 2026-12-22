import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';

enum BlePermission { granted, denied, permanentlyDenied, restricted, limited, unknown }

class PermissionService {

  Future<BlePermission> request() async {
    final statuses = await (await _nedded()).request();

    if(statuses.values.every((s) => s.isGranted)) {
      return BlePermission.granted;
    }
    if(statuses.values.any((s) => s.isPermanentlyDenied)) {
      return BlePermission.permanentlyDenied;
    }
    if(statuses.values.any((s) => s.isRestricted)) {
      return BlePermission.restricted;
    }
    if(statuses.values.any((s) => s.isLimited)) {
      return BlePermission.limited;
    }
    return BlePermission.denied;
  }

  Future<List<Permission>> _nedded() async {
    if(!Platform.isAndroid) return [Permission.bluetooth];

    final info = await DeviceInfoPlugin().androidInfo;
    return info.version.sdkInt >= 31 // means android 12 or higher
    ? [Permission.bluetoothScan, Permission.bluetoothConnect]
    : [Permission.locationWhenInUse];
  }
}