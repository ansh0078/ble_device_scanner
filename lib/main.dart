import 'package:ble_device_scanner/screens/device_screen.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const BleApp());
}

class BleApp extends StatelessWidget {
  const BleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: DeviceScreen()
    );
  }
}
